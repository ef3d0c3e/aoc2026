WITH RECURSIVE s(line, rest) AS (
  SELECT '', readfile('input') || char(10)
  UNION ALL
  SELECT substr(rest, 1, instr(rest, char(10)) - 1),
         substr(rest, instr(rest, char(10)) + 1)
  FROM s WHERE rest <> ''
),
nums AS (SELECT CAST(line AS INTEGER) n FROM s WHERE trim(line) <> ''),
top AS (
  SELECT n, row_number() OVER (ORDER BY count(*) DESC) r
  FROM nums GROUP BY n ORDER BY count(*) DESC LIMIT 3
)
SELECT (SELECT n FROM top WHERE r=1)
     * (SELECT n FROM top WHERE r=2)
     * (SELECT n FROM top WHERE r=3);
