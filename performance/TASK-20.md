# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: 419597  Rows returned by B: 419597
How I proved they are identical: I ran `A EXCEPT B` and `B EXCEPT A`. Both returned 0 rows, and both queries return 419,597 rows.

## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)
Both plans are the same.

| Operator | Physical | Logical | What it does | Why SQL Server chose it |
|---|---|---|---|---|
| Index Scan (StudentProfiles) | Index Scan | Index Scan | Reads all students | We need every student, so there is no filter |
| Index Scan (Enrollments) | Index Scan | Index Scan | Reads all enrollments | Every student must be checked against it |
| Index Seek (Enrollments) | Index Seek | Index Seek | Finds one student's enrollments by StudentId | Part of the Adaptive Join. It ran 0 times |
| Adaptive Join | Adaptive Join | Left Semi Join | Matches students to enrollments and keeps each student once | Many rows, so it used a hash join |
| Sort | Sort | Sort | Orders by StudentNumber, then Id | The join output is not ordered |
| Parallelism | Parallelism | Gather Streams | Merges the threads into one result | The query is big enough to run in parallel |
| SELECT | n/a | n/a | Returns the rows | n/a |

The estimate was 116,375 rows but the actual was 419,597. This is the same in both plans.


## 4. Duplicate enrollments (where each plan removes them)
Both plans remove duplicates in the Adaptive Join (Left Semi Join). It keeps a student once, even if the student has many enrollments. Plan A has no Distinct operator, because SQL Server rewrote `JOIN + DISTINCT` as a semi join. It can do this because `s.Id` is the primary key.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- **Index Scan:** StudentProfiles and Enrollments
- **Index Seek:** Enrollments (in the plan, but ran 0 times)
- **Sort:** after the join, for ORDER BY
- **Aggregate:** none
- **Table Scan:** none

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)


## 7. Five runs after warm-up
![Five runs](screenshots/05-five-runs-results.png)

| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  | 3566           | 2919           |
| 2   | B → A  | 3351           | 2919           |
| 3   | A → B  | 2913           | 3665           |
| 4   | B → A  | 2875           | 6448           |
| 5   | A → B  | 2931           | 2893           |
| Avg |        | 3127           | 3769           |


## 8. Comparison
| Metric | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows | 419,597 | 419,597 |
| Logical reads | 20,262  | 20,262  |
| Physical reads | FILL (warm run) | FILL (warm run) |
| Average CPU time (ms) | 3896 | 3556 |
| Average elapsed time (ms) | 3127 | 3769 (3099 without run 4) |
| Main logical operators | Left Semi Join, Sort, Gather Streams | Left Semi Join, Sort, Gather Streams |
| Main physical operators | Adaptive Join, Index Scan x2, Index Seek, Sort, Parallelism | Adaptive Join, Index Scan x2, Index Seek, Sort, Parallelism |
| Estimated subtree cost | FILL | FILL |
| Final conclusion | Equal performance | Equal performance |

## 9. Conclusion
Over 5 warm runs, A averaged 3127 ms and B averaged 3769 ms. B's average is high because of one bad run (run 4: 6448 ms elapsed but only 2576 ms CPU, so it was waiting). Without it, B averaged 3099 ms. The medians are almost the same (A 2931 ms, B 2919 ms). The plans, logical reads (20,262) and cost are the same, so there is no real difference. The gap is noise.

**Could it flip?** Yes.
- If DISTINCT were on a column that is not unique, A would need extra work and be slower.
- If the index on StudentId were dropped, the plan would change.
- If the data became small or filtered, SQL Server could pick a different join.

I would use B (EXISTS) in production, because it says exactly what we want and does not depend on the rewrite.