# Task 20 — Developer A vs. Developer B

## 1. Same result?

Rows returned by A: **419,597**  Rows returned by B: **419,597**

how I proed they are indetical: I ran query that returns four numbers, the row
count of each query(A and B) the number of rows that are in a and not in B with `A EXCEPT B` and vice-versa  
for B to A `B EXCEPT A`, the counts are equal and both difference are 0 (onlyinA = 0 , onlyinB = 0), so the both results cotains the same rows, 
both queries also end with the same `ORDER BY s.StudentNumber, s.id`.

## 2. Actual execution plans
They are in perfomance/screechots folder



## 3. Operators (every operator: what it does, why SQL Server chose it)

A and B produce the **same plan**: SQL Server rewrote A's `JOIN + DISTINCT` into the same semi join as B's `EXISTS` (only student columns are returned and `s.Id` is unique).
Note: the logical are wrapped inside the logical operator

| Physical (Logical) | What it does | Why chosen |
|---|---|---|
| Index Scan (Index Scan): `StudentProfiles.UQ_StudentProfiles_StudentNumber` | Reads all 419,597 students | No filter, so all rows are needed; narrowest index holding `Id` + `StudentNumber` |
| Index Scan (Index Scan): `Enrollments.UQ_Enrollments_SectionStudent` | Reads `StudentId` of 2,038,870 enrollments | One scan of a narrow index is cheaper than 419,597 lookups |
| Index Seek (Index Seek): `Enrollments.IX_Enrollments_StudentStatus` | Loop alternative; **never ran** (0 executions) | Kept as a backup branch by the Adaptive Join |
| Adaptive Join (Left Semi Join) | Keeps each student once if an enrollment exists | Chooses hash vs. loops at run time; 419.6K rows arrived (116.4K estimated), so it used hash |
| Sort (Sort) | Orders by `StudentNumber, Id` | Required by `ORDER BY`; the hash join loses the order |
| Parallelism (Gather Streams) | Merges 8 threads, keeping the order | Cost 16.69 is above the parallelism threshold |
| SELECT | Returns the rows | Root of the plan |



## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)

| Operator | In plan A | In plan B | Table |
|---|---|---|---|
| Index Seek | yes, but **never executed** (Executes = 0) | yes, but **never executed** (Executes = 0) | `delivery.Enrollments` |
| Index Scan | yes, 419,597 rows | yes, 419,597 rows | `identity.StudentProfiles` |
| Index Scan | yes, 2,038,870 rows | yes, 2,038,870 rows | `delivery.Enrollments` |
| Table Scan | no | no | — (every table has a clustered index, so none is a heap) |
| Sort | yes, `StudentNumber, Id` | yes, `StudentNumber, Id` | result of the join (student rows) |
| Aggregate | **no**: the `DISTINCT` was turned into a semi join | no | — |

## 6. STATISTICS IO and TIME
 
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
 
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)
 
One normal run of each query (warm cache, rows returned to the client), with `SET STATISTICS IO ON` and `SET STATISTICS TIME ON`:
 
| | Developer A | Developer B |
|---|---|---|
| Logical reads `Enrollments` | 17,919 | 17,919 |
| Logical reads `StudentProfiles` | 2,343 | 2,343 |
| **Total logical reads** | **20,262** | **20,262** |
| Physical reads | 0 | 0 |
| Worktable reads | 0 | 0 |
| CPU time | 1,650 ms | 1,607 ms |
| Elapsed time | 433 ms | 407 ms |
 
- **Same logical reads**: both run the same plan and read the sam pages.
- **Physical reads 0**: the pages were already in memory. On the very first (cold) run the same 20,262 pages came from disk through read-ahead (17,575 + 2,208 read-ahead reads).
- **Scan count 9**: 8 parallel threads + 1 coordinator.
- **Worktable 0**: the sort and the hash join fit in memory (no spill to `tempdb`).
- **CPU ≈ 4 × elapsed**: 8 threads work at the same time.
- **Times are almost equal** (B 26 ms faster in this run). Single runs vary: one earlier run of A took 1,930 ms because the machine was busy. That is why 20.7 repeats the measurement five times.


