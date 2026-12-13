m4_divert(-1)
m4_define(`IN', m4_include(INPUT))
m4_define(`field', `m4_regexp(IN, `$1: *\([a-z0-9]+\)', `\1')')
m4_define(`SEED', field(`Seed'))m4_define(`L0', m4_len(SEED))
m4_ifdef(`OFFSET', `', `m4_define(`OFFSET', 0)')
m4_define(`dec', `m4_patsubst(`$1', `^0+\(.\)', `\1')')m4_dnl no octal
m4_define(`big', `dec(m4_substr(`$1', 0, m4_eval(m4_len(`$1') - 6))), dec(m4_substr(`$1', m4_eval(m4_len(`$1') - 6)))')
m4_define(`bnorm', `m4_eval($1 + ($2 + 1000000000) / 1000000 - 1000), m4_eval(($2 + 1000000000) % 1000000)')
m4_define(`mul', `_mul(m4_eval($1 / 1000), m4_eval($1 % 1000), m4_eval($2 / 1000), m4_eval($2 % 1000))')
m4_define(`_mul', `bnorm(m4_eval($1 * $3 + ($1 * $4 + $2 * $3) / 1000), m4_eval(($1 * $4 + $2 * $3) % 1000 * 1000 + $2 * $4))')
m4_define(`tri', `mul(m4_eval($1 / (2 - $1 % 2)), m4_eval(($1 + 1) / (1 + $1 % 2)))')
m4_define(`bge', `m4_eval($1 > $3 || ($1 == $3 && $2 >= $4))')
m4_dnl bs(lo, hi, q): smallest n in [lo, hi] with tri(n) >= q
m4_define(`bs', `m4_ifelse($1, $2, $1, `_bs($1, $2, m4_eval(($1 + $2) / 2), $3, $4)')')
m4_define(`_bs', `m4_ifelse(bge(tri($3), $4, $5), 1, `bs($1, $3, $4, $5)', `bs(m4_incr($3), $2, $4, $5)')')
m4_define(`charAt', `m4_ifelse(m4_eval($1 == 0 && $2 <= L0), 1, `m4_substr(SEED, m4_decr($2), 1)',
  `_ca(bs(1, 33554432, bnorm($1, $2 - L0)), bnorm($1, $2 - L0))')')
m4_define(`_ca', `charAt(bnorm(0, 2 * $1 - _sub($2, $3, tri(m4_decr($1)))))')
m4_define(`_sub', `(($1 - $3) * 1000000 + $2 - $4)')
m4_define(`pw', `m4_ifelse(m4_eval($3 < field(`Password length')), 1,
  `charAt(bnorm($1, $2 + field(`Password start') + $3))`'pw($1, $2, m4_incr($3))')')
m4_divert(0)pw(big(000000`'OFFSET), 0)
