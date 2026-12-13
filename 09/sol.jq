def shapes: {"|":[1,0,1,0], "-":[0,1,0,1], "F":[0,1,1,0],
             "7":[0,0,1,1], "L":[1,1,0,0], "J":[1,0,0,1]};
def costs: {"|":2, "-":3, "F":5, "7":7, "L":11, "J":13};

shapes as $shapes
| ($shapes | with_entries({key: (.value | tojson), value: .key})) as $shapeOf
| (split("\n") | map(select(length > 0) | split(""))) as $rows
| ($rows | length) as $H | ($rows[0] | length) as $W | ($H * $W) as $N
| [$rows[][]] as $grid
| [range($N) | select($grid[.] != "#")] as $cells

# neighbour of cell i on side d is $nb[4i+d]; -1 off the board or on a "#"
| [range($N) as $i | ($i / $W | floor) as $r | ($i % $W) as $c
   | [[$r-1,$c], [$r,$c+1], [$r+1,$c], [$r,$c-1]][] as [$y, $x]
   | if $y < 0 or $y >= $H or $x < 0 or $x >= $W or $rows[$y][$x] == "#"
     then -1 else $y * $W + $x end] as $nb

| def sides($i): [.e[4*$i, 4*$i + 1, 4*$i + 2, 4*$i + 3]];

  def set($i; $d; $v):
    if .e[4*$i + $d] != null then . else
      $nb[4*$i + $d] as $j
      | .e[4*$i + $d] = $v | .e[4*$j + ($d + 2) % 4] = $v | .changed = true
      | if $v == 0 then . else
          .p[$i] as $a | .p[$j] as $b | .p[$a] = $b | .p[$b] = $a | .on += 1
        end
    end;

  def sweep:
    reduce $cells[] as $i (.;
      sides($i) as $s
      | [range(4) | select($s[.] == null)] as $unk
      | ($s | map(select(. == 1)) | length) as $on
      | if $unk == [] then .
        elif $on == 2 then reduce $unk[] as $d (.; set($i; $d; 0))
        elif $on + ($unk | length) == 2 then reduce $unk[] as $d (.; set($i; $d; 1))
        elif $part == 2 and $on == 1 and .on + 1 < ($cells | length) then
          .p[$i] as $end
          | reduce ($unk[] | select($nb[4*$i + .] == $end)) as $d (.; set($i; $d; 0))
        else . end);

  def price($i; $shape):
    costs[$shape] * (1 + ($i / $W | floor) + 1000 * ($i % $W));

{
  e: [range($N) as $i | range(4) as $d
      | if $grid[$i] == "#" or $nb[4*$i + $d] < 0 then 0 else null end],
  p: [range($N)], on: 0, changed: true
}
| reduce ($cells[] | select($grid[.] != ".")) as $i
    (.; reduce range(4) as $d (.; set($i; $d; $shapes[$grid[$i]][$d])))
| until(.changed | not; .changed = false | sweep)
| [$cells[] as $i | $shapeOf[sides($i) | tojson] as $shape
   | if $shape then price($i; $shape)
     elif $part == 2 then error("cell \($i) undetermined")
     else empty end]
| add // 0
