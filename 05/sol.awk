#!/usr/bin/awk -f

function oct(v, s) {
    if (v == 0) return 0
    s = ""
    while (v > 0) { s = (v % 8) s; v = int(v / 8) }
    return s + 0
}

function press(v, i, s) {
    if (op[i] == "app") return v == 0 ? a[i] : (v "" a[i]) + 0
    if (op[i] == "mul") return v * a[i]
    if (op[i] == "div") return int(v / a[i])
    if (op[i] == "rep") { s = v ""; gsub(a[i], b[i], s); return s + 0 }
    if (op[i] == "oct") return oct(v)
    if (op[i] == "bksp") return int(v / 10)
}

{
    for (f = 1; f <= NF; f++) {
        t = $f; gsub(/[][]/, "", t)
        n++
        if (t ~ /^[0-9]+->[0-9]+$/) { op[n] = "rep"; split(t, p, "->"); a[n] = p[1]; b[n] = p[2] }
        else if (t ~ /^\*[0-9]+$/) { op[n] = "mul"; a[n] = substr(t, 2) + 0 }
        else if (t ~ /^\/[0-9]+$/) { op[n] = "div"; a[n] = substr(t, 2) + 0 }
        else if (t ~ /^[0-9]+$/) { op[n] = "app"; a[n] = t + 0 }
        else if (t == "oct" || t == "bksp") op[n] = t
        else { print "error: " $f > "/dev/stderr"; exit 1 }
    }
}

END {
    if (PRESSES == "") PRESSES = 3
    seen[0] = 1; front[0] = 1; live = 1
    for (step = 0; live && (PRESSES == 0 || step < PRESSES); step++) {
        split("", next_); live = 0
        for (v in front)
            for (i = 1; i <= n; i++) {
                w = press(v + 0, i)
                if (MAXV != "" && w > MAXV + 0) continue
                w = sprintf("%d", w)
                if (!(w in seen)) { seen[w] = 1; next_[w] = 1; live = 1 }
            }
        split("", front)
        for (w in next_) front[w] = 1
    }
    for (v in seen) { sum += v; cnt++ }
    printf "%d\n", sum
}
