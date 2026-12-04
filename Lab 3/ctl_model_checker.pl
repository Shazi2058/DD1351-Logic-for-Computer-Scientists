/* ctl_model_checker.pl
    This file written 2026 by Muhammad Shahwaiz Abbasi and Husien Jewad
 -----------------------------------------------------------------------
    How to Run all tests:
    cd tests
    swipl -g "['run_all_tests.pl'], run_all_tests('../ctl_model_checker.pl')" -g halt

    How to Run specific test:
    Test file that is SUPPOSED TO BE CORRECT
    swipl -s ctl_model_checker.pl -g "verify('Correct model.txt') -> (writeln('TEST PASSED: Correct proof verified'), halt(0)) ; (writeln('TEST FAILED: Should have been valid, but failed'), halt(1))"

    Test file that is SUPPOSED TO BE INCORRECT
    swipl -s ctl_model_checker.pl -g "(\\+ verify('Incorrect model.txt') -> (writeln('TEST PASSED: Error correctly caught'), halt(0)) ; (writeln('TEST FAILED: Incorrect proof was wrongly accepted'), halt(1)))"
*/

% Load model, initial state and formula from file.
verify(Input) :-
    see(Input), read(T), read(L), read(S), read(F), seen,
    check(T, L, S, [], F).

% check(T, L, S, U, F)
% T - The transitions in form of adjacency lists
% L - The labeling
% S - Current state
% U - Currently recorded states
% F - CTL Formula to check.
%
% Should evaluate to true iff the sequent below is valid.
%
% (T,L), S |- F
% U

% Literals
% X
check(_, L, S, [], X) :-
    member([S, S_Labels], L),  % 
    member(X, S_Labels). 
% neg(X)
check(_, L, S, [], neg(X)) :-
    member([S, S_Labels], L),
    \+ member(X, S_Labels).

% And
check(T, L, S, [], and(F,G)) :-
    check(T, L, S, [], F),
    check(T, L, S, [], G).

% Or
check(T, L, S, [], or(F,_)) :-
    check(T, L, S, [], F).
check(T, L, S, [], or(_,G)) :-
    check(T, L, S, [], G).

% AX
check(T, L, S, [], ax(F)) :-
    member([S, S_Next], T),
    check_all(T, L, S_Next, [], F).

% EX
check(T, L, S, [], ex(F)) :-
    member([S, S_Next], T),
    member(Next, S_Next),
    check(T, L, Next, [], F).

% AG1 
check(_, _, S, U, ag(_)) :-
    member(S, U).
% AG2
check(T, L, S, U, ag(F)) :-
    \+ member(S, U),
    check(T, L, S, [], F),
    member([S, S_Next], T),
    check_all(T, L, S_Next, [S|U], ag(F)).

% EG1 
check(_, _, S, U, eg(_)) :-
    member(S, U).
% EG2
check(T, L, S, U, eg(F)) :-
    \+ member(S, U),
    check(T, L, S, [], F), 
    member([S, S_Next], T),
    member(Next, S_Next),
    check(T, L, Next, [S|U], eg(F)).

% EF1 
check(T, L, S, U, ef(F)) :-
    \+ member(S, U),
    check(T, L, S, [], F).
% EF2
check(T, L, S, U, ef(F)) :-
    \+ member(S, U), 
    member([S, S_Next], T),
    member(Next, S_Next),
    check(T, L, Next, [S|U], ef(F)).

% AF1 
check(T, L, S, U, af(F)) :-
    \+ member(S, U),
    check(T, L, S, [], F).
% AF2
check(T, L, S, U, af(F)) :-
    \+ member(S, U),
    member([S, S_Next], T),
    check_all(T, L, S_Next, [S|U], af(F)).

% Check all states in a list
check_all(_, _, [], _, _). 
check_all(T, L, [S|Rest], U, F) :-
    check(T, L, S, U, F),
    check_all(T, L, Rest, U, F).