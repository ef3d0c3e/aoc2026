{ part, input }:
let
  inherit (builtins) match elemAt head filter isString split readFile foldl'
    attrNames attrValues mapAttrs intersectAttrs removeAttrs zipAttrsWith fromJSON;

  gcd = a: b: if b == 0 then (if a < 0 then -a else a) else gcd b (a - a / b * b);

  lin = a: u: b: v:
    let
      s = foldl' (acc: k: let c = a * (u.${k} or 0) + b * (v.${k} or 0); in
        if c == 0 then acc else acc // { ${k} = c; }) { } (attrNames (u // v));
      g = foldl' gcd 0 (attrValues s);
    in mapAttrs (_: c: c / g) s;

  eqn = terms: lin 1 (zipAttrsWith (_: foldl' builtins.add 0) terms) 0 { };

  num = s: fromJSON (head (match "[+]?(.*)" s));
  parse = l:
    let
      at  = match "([A-Z]+) is at (.+),(.+)" l;
      off = match "([A-Z]+) is (.+),(.+) from ([A-Z]+)" l;
      mid = match "([A-Z]+) is between ([A-Z]+) and ([A-Z]+)" l;
      e = elemAt;
    in
    if at != null then eqn [{ ${e at 0} = 1; x = -num (e at 1); y = -num (e at 2); }]
    else if off != null then eqn [{ ${e off 0} = 1; x = -num (e off 1); y = -num (e off 2); } { ${e off 3} = -1; }]
    else if mid != null then eqn [{ ${e mid 0} = 2; } { ${e mid 1} = -1; } { ${e mid 2} = -1; }]
    else throw "invalid: ${l}";

  elim = r: p: q: lin q.${p} r (-r.${p}) q;

  pivots = foldl'
    (piv: r0:
      let
        r = foldl' (r: p: elim r p piv.${p}) r0 (attrNames (intersectAttrs piv r0));
        vars = attrNames (removeAttrs r [ "x" "y" ]);
        p = head vars;
      in
      if vars == [ ] then (if r == { } then piv else throw "inconsistent instructions")
      else mapAttrs (_: q: if q ? ${p} then elim q p r else q) piv // { ${p} = r; })
    { }
    (map parse (filter (l: isString l && l != "") (split "\n" (readFile input))));

  locate = n:
    let
      r = pivots.${n} or { };
      coord = k: let a = -(r.${k} or 0); in
        assert a - a / r.${n} * r.${n} == 0; toString (a / r.${n});
    in
    if attrNames (removeAttrs r [ "x" "y" ]) != [ n ] then throw "${n} is not determined"
    else "${coord "x"},${coord "y"}";
in
locate (if part == 1 then "SHOVEL" else "X") + "\n"
