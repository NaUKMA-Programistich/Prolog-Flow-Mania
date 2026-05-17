getRes(Xsize, Ysize, ColorCount, Pairs, Solution, AllSolutions) :-
	getRandomCorrectBoard(Xsize, Ysize, ColorCount, Pairs),
	getAllSolutions(Xsize,Ysize, Pairs, Solution, AllSolutions).

solve( Xsize, Ysize, Pairs, Solution ) :-
	generateEmptyBoard( Xsize, Ysize, Board ),
	fillBoard( Pairs, Board ),
	findSolution(Pairs, Board, Solution ),
    checkLength(Xsize, Ysize, Solution), !.

getAllSolutions( Xsize, Ysize, Pairs, Solution, AllSolutions ) :-
	solve(Xsize, Ysize, Pairs, Solution),
    generateEmptyBoard( Xsize, Ysize, Board2 ),
	fillBoard( Pairs, Board2 ),
	findAllOther(Pairs, Board2, Solution, AllSolutions), !.

checkLength(Xsize, Ysize, Solution) :-
    checkLength(Solution, X),
    X is (Xsize * Ysize).
    
checkLength([], 0).
checkLength([Route|Solution], X) :-
    length(Route, Y),
    checkLength(Solution, Z),
    X is Y + Z.

generateEmptyBoard( Xsize, Ysize, Board ) :-
	generateEmptyBoard( Xsize, Ysize, Board, [] ).
generateEmptyBoard( 0, _, Board, Board ) :- !.
generateEmptyBoard( Xsize, Ysize, Board, 	I ) :-
	NextX is Xsize - 1,
	length( H, Ysize ),
	generateEmptyBoard( NextX, Ysize, Board, [H|I] ).

fillBoard( Pairs, Board ) :-
	fillBoard( Pairs, Board, 1 ).
fillBoard( [Pair|Pairs], Board, I ) :-
	Pair = ( (X1, Y1), (X2, Y2) ),	
	row( Board, X1, X ),
	nth1( Y1, X, I ),
	row( Board, X2, Y ),
	nth1( Y2, Y, I ),
	NextI is I + 1,
	fillBoard( Pairs, Board, NextI ).

fillBoard( [], _Board, _ ).

findSolution( Pairs, Board, Routes ) :-
	findSolution( Pairs, Board, Routes, 1 ).

findSolution( [H|T], Board, [Route|Solution], I ) :- 
	H = ( (StartX, StartY), (EndX, EndY) ),
	findPath( StartX, StartY, EndX, EndY, Board, Route, I), 
	NextI is I + 1,
	length(Route,X), 
	X \== 0,
	fillWithNum( Board, Route, I ),
	findSolution( T, Board, Solution, NextI ).

findSolution( [], _Board,  [] , _ ) :- !.

findAllOther(Pairs, Board, Routes, AllSolutions ) :-
    findAllOther( Pairs, Board, Routes, AllSolutions, 1 ).

findAllOther([H|T], Board, [RouteCurr|Solution], AllSolutions, I ) :-
    H = ( (StartX,StartY), (EndX,EndY) ),
    findall(Route, findPath( StartX, StartY, EndX, EndY, Board, Route, I), CurrSolutions),
    NextI is I + 1,
    fillWithNum( Board, RouteCurr, I ),
    findAllOther(T, Board, Solution, NextSolutions, NextI ),
    ( length(Solution, 0),  append([CurrSolutions],[],AllSolutions) ;append([CurrSolutions], NextSolutions, AllSolutions)).

findAllOther( [], _Board,  [] , _, _ ) :- !.

findPath( X1, Y1, X2, Y2, Board, [ (X1, Y1) | Route ], I ) :-
	findPath( X1, Y1, X2, Y2, Board,  Route, [(X2, Y2)], I ).

findPath( X1, Y1, X2, Y2, Board, Route, Route, I ) :-
	(X1,Y1) \== (X2,Y2), 
	conn( X1, Y1, X2, Y2, Board, I ).

findPath( X1, Y1, X2, Y2, Board, Route, Visited, I ) :-
	(X1,Y1) \== (X2,Y2),	
	conn( CurrentX, CurrentY, X2, Y2, Board, I),
	\+ member( (CurrentX, CurrentY), Visited ), 
	findPath(X1, Y1, CurrentX, CurrentY, Board, Route, [(CurrentX, CurrentY)|Visited ], I ).  

conn( X1, Y1, X2, Y2, Board, I ) :- 
	node( Board, X2, Y2, I ),
	X1 is X2, 
	Y1 is Y2 - 1.
conn( X1, Y1, X2, Y2, Board, I ) :-
	node( Board, X2, Y2, I ),
	X1 is X2,
	Y1 is Y2 + 1.
conn( X1, Y1, X2, Y2, Board, I ) :-
	node( Board, X2, Y2, I ),
	X1 is X2 + 1,
	Y1 is Y2.
conn( X1, Y1, X2, Y2, Board, I ) :-
	node( Board, X2, Y2, I ),	
	X1 is X2 - 1,
	Y1 is Y2.

node( Board, X, Y, Val ) :-
	row( Board, X, Z ),
	nth1( Y, Z, Val ).

putNum( Board, (X, Y), Num) :-
	row( Board, X, Z ),
	nth1( Y, Z, Num2 ),
	Num2 is Num.

fillWithNum( Board, [H|T], Num ) :-
	H = (_,_),
	putNum(Board, H, Num),
	fillWithNum( Board, T, Num ). 
fillWithNum( _Board, [], _ ).

	
row( [_|Tail], X, List ) :-
	X > 1,
	NextX is X - 1,
	row( Tail, NextX, List ).
row( [T|_], 1, T).

generateRandomBoard(Xsize, Ysize, ColorCount, BoardDots) :-
    generateAllDots(Xsize, Ysize, Dots),
    chooseDots(Dots, ColorCount, ChosenDots),
    pairDots(ChosenDots, BoardDots).

generateAllDots(Xsize, Ysize, Dots) :-
    findall(Dot, (
        between(1, Xsize, X),
        between(1, Ysize, Y),
        Dot = (X, Y)
    ), Dots).

chooseDots(Dots, ColorCount, ChosenDots) :-
    Amount is ColorCount * 2,
    randomDots(Amount, Dots, ChosenDots).

randomDots(Len, List, Dots) :-
    length(Dots, Len),
    randomDots_(Dots, List).

randomDots_([], _).
randomDots_([H|T], [E|List]) :-
    (   (H, T0) = (E, T)
    ;   T0 = [H|T]
    ),
    randomDots_(T0, List).

pairDots([], []).
pairDots([(X1,Y1), (X2,Y2)|T], [((X1,Y1),(X2,Y2))|Pairs]) :-
    pairDots(T, Pairs).

getFirstCorrectBoard(Xsize, Ysize, ColorCount, Pairs, Solution) :-
    generateRandomBoard(Xsize, Ysize, ColorCount, Pairs),
    solve( Xsize, Ysize, Pairs, Solution ).

getRandomCorrectBoard(Xsize, Ysize, ColorCount, CorrectPairs) :-
    findall(Pairs, generateRandomBoard(Xsize, Ysize, ColorCount, Pairs), PairsList),
    getRandomBoard(Xsize, Ysize, ColorCount, PairsList, _, CorrectPairs).

getRandomBoard(Xsize, Ysize, ColorCount, PairsList, _, CorrectPairs) :-
    length(PairsList, PairsLen),
    RandomNum is random(PairsLen),
    nth0(RandomNum, PairsList, RandomPairs),
    (   solve( Xsize, Ysize, RandomPairs, _ ), CorrectPairs = RandomPairs, !; getRandomBoard(Xsize, Ysize, ColorCount, PairsList, _, CorrectPairs)).