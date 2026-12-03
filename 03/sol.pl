:- initialization(main, main).
:- dynamic t/2.

square(R, C, DR, DC) :-
    t(R, C),
    t(R2, C2), DC is C2 - C, DC > 0, DR is R2 - R, DR >= 0,
    R3 is R + DC, C3 is C - DR, t(R3, C3),
    R4 is R2 + DC, C4 is C2 - DR, t(R4, C4).

% part 1
count(1, N) :- aggregate_all(count, square(_, _, 0, _), N).
% part 2
count(2, N) :- aggregate_all(count, square(_, _, _, _), N).

load(File) :-
    read_file_to_string(File, Str, []),
    split_string(Str, "\n", "", Lines),
    forall((nth0(R, Lines, Line), sub_atom(Line, C, 1, _, '#')),
           assertz(t(R, C))).

main :-
    current_prolog_flag(argv, Argv),
    (Argv = [P|Rest] -> atom_number(P, Part); Part = 1, Rest = []),
    (Rest = [File|_] -> true; File = input),
    load(File),
    count(Part, N),
    format("~d~n", [N]).
