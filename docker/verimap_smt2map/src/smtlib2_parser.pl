% (c) 2014-2023 Lehrstuhl fuer Softwaretechnik und Programmiersprachen,
% Heinrich Heine Universitaet Duesseldorf
% This software is licenced under EPL 1.0 (http://www.eclipse.org/org/documents/epl-v10.html)

% https://prob.hhu.de/w/index.php?title=Main_Page

:- set_prolog_flag(double_quotes, codes).

parse_smtlib2(Source, ListOfCommands) :-
  reset_parser,
  phrase(commands(ListOfCommands),Source).  


% meta magic
% at_least_once consumes rule A at least once and returns a list
% multiple_times consumes rule A zero or more times

:- meta_predicate multiple_times(3,-,-,-).
:- meta_predicate at_least_once(3,-,-,-).
at_least_once(A,[Partial|List]) -->
  call(A,Partial), ws,
  !,
  multiple_times(A,List).
at_least_once(A,_) -->  err_message(A).

%err_message(Expected) -->  {line_counter(N), format(user_error,"! Unrecognized ~w on line ~w.",[Expected,N]),fail}.
%err_message(_) --> any_chars_but_newline(S), !, {format(user_error,"! '~s'",[S]),fail}.
err_message(Expected) -->  {line_counter(N), write([Expected,N]),fail}.
err_message(_) --> any_chars_but_newline(S), !, {write([S]),fail}.


multiple_times(A,[Partial|List]) -->
  call(A,Partial), ws,
  multiple_times(A,List).
multiple_times(_A,[],In,In).

:- meta_predicate multiple_times_no_whitespace(3,-,-,-).
:- meta_predicate at_least_once_no_whitespace(3,-,-,-).
at_least_once_no_whitespace(A,[Partial|List]) -->
  call(A,Partial),
  multiple_times_no_whitespace(A,List).

multiple_times_no_whitespace(A,List) -->
  at_least_once_no_whitespace(A,List).
multiple_times_no_whitespace(_A,[],In,In).




% grammar rules
commands(Cmds) --> real_ws, !, commands(Cmds).
commands([Command|Commands]) -->
         command(Command), { 
          ffwritenl(command(Command))
         }, !,
         commands(Commands).
commands(Commands) --> ";", any_chars_but_newline(_), newline, !, {ffwritenl('comment')}, commands(Commands).
commands([]) --> !.

%commands(_,_,_) :- line_counter(N), format("Syntax error on line ~w.~n",[N]),fail.
commands(_) --> err_message(command).


:- dynamic line_counter/1.
reset_parser :- retractall(line_counter(_)), assertz(line_counter(0)).
line_counter(0).
inc_line_counter :-
   retract(line_counter(N)), % debug_println(5,processed_line(N)),
   N1 is N+1, assertz(line_counter(N1)).

newline --> [10],!, {inc_line_counter}.
newline --> [13],!, {inc_line_counter}.

command(Command) --> open_paren, !, command1(Command).

:- discontiguous command1/3.

command1(set_logic(Logic)) --> "set-logic", !, ws, symbol(Logic), close_paren(set_logic).
command1(set_option(Option)) --> "set-option", !, ws, attribute(Option), close_paren(set_option).
command1(set_info(Info)) --> "set-info", !, ws, attribute(Info), close_paren(set_info).
command1(set_info(Info)) --> "meta-info", !, ws, attribute(Info), close_paren(meta_info).
command1(reset) --> "reset", !, close_paren(reset).


% ( declare-datatypes ( <sort_dec> ^n+1 ) ( <datatype_dec>  ^n+1 ) )
command1(declare_datatypes(SortDecs,DatatypeDecs)) --> "declare-datatypes",!, ws, 
        open_paren, at_least_once(sort_dec,SortDecs), ws, ")", ws,
        open_paren, at_least_once(datatype_dec,DatatypeDecs), ws, ")", ws,
        close_paren(declare_datatypes).

%<datatype_dec>  ::= ( <constructor_dec> + ) | ( par ( <symbol > + ) ( <constructor_dec> + ) )
datatype_dec(DatatypeDec) -->  open_paren, at_least_once(constructor_dec,DatatypeDec), 
        close_paren(datatype_dec). 
%%% TODO par (..... ) 

% ( declare-datatype <symbol >  <datatype_dec> )
command1(declare_datatype(Name,DatatypeDec)) --> "declare-datatype",!, ws, 
        symbol(Name), ws, 
        datatype_dec(DatatypeDec),
        close_paren(declare_datatype).

% <sort_dec>  ::= ( <symbol >  <numeral >  )
sort_dec((sort(Name),arity(Arity))) -->  open_paren, symbol(Name), ws, numeral(Arity), 
        close_paren(sort_dec). 

%<constructor_dec>  ::= ( <symbol> <selector_dec> * )
constructor_dec((Name,Selectors)) -->  
        open_paren, symbol(Name), ws, 
        multiple_times(selector_dec,Selectors), 
        close_paren(constructor_dec). 

%<selector_dec>  ::= ( <symbol >  <sort>  )
selector_dec((sel(Name),Sort)) -->  
        open_paren, 
        symbol(Name), ws, 
        smt_sort(Sort), 
        close_paren(selector_dec). 


command1(declare_sort(Name,Arity)) --> "declare-sort", !, ws,
        symbol(Name), ws, numeral(Arity), close_paren(declare_sort).
command1(define_sort(Name,Parameters,Sort)) --> "define-sort", !, ws,
        symbol(Name), ws, open_paren, multiple_times(symbol,(Parameters)), ")", ws,
        !,
        must_be_smt_sort(Sort), close_paren(define_sort).
command1(declare_fun(Name,Parameters,Result)) --> "declare-fun", ws, !,
       must_be_symbol(Name), ws,
       %{ffwritenl(Name)},
       open_paren, multiple_times(smt_sort,Parameters), ws, ")", ws,
       %{ffwritenl(Parameters)},
       possibly_in_paren(must_be_smt_sort(Result)), close_paren(declare_fun).
command1(define_fun(Name,Parameters,Result,Term)) --> "define-fun", ws, !,
       symbol(Name), ws, open_paren, multiple_times(sorted_var,Parameters), ws, ")", ws,
       !,
       must_be_smt_sort(Result), ws, must_be_term(Term), close_paren(define_fun).
command1(push(Num)) --> "push", !, ws, numeral(Num), close_paren(push).
command1(pop(Num)) --> "pop", !, ws, numeral(Num), close_paren(pop).
command1(assert(Term)) --> "assert", ws, !,
        must_be_term(Term), close_paren(assert).
command1(check_sat) --> "check-sat", !, close_paren(check_sat).
command1(get_assert) --> "get-assert", !, close_paren(get_assert).
command1(get_proof) --> "get-proof", !, close_paren(get_proof).
command1(get_model) --> "get-model", !, close_paren(get_model).
command1(get_unsat_core) --> "get-unsat-core", !, close_paren(get_unsat_core).
command1(get_value(Terms)) --> "get-value", ws, !, open_paren, at_least_once(term,Terms), ws, ")", close_paren(get_value).
command1(get_assign) --> "get-assign", !, close_paren(get_assign).
command1(get_option(Name)) --> "get-option", ws, !, keyword(Name), close_paren(get_option).
command1(get_info(Name)) --> "get-info", ws, !, keyword(Name), close_paren(get_info).
command1(exit) --> "exit", !, close_paren(exit).
command1(_) --> err_message(command).


open_paren --> ws, "(", ws.

close_paren(Ctxt) --> real_ws, !, close_paren(Ctxt).
close_paren(_) --> ")",!.
close_paren(Ctxt) --> err_message(closing_parenthesis(Ctxt)).

possibly_in_paren(Any) --> open_paren, Any, !, close_paren(possibly_in_paren).
possibly_in_paren(Any) --> Any.

%command(_,In,_) :- !, atom_codes(A,In), format('Parsing failed on: ~w~n',[A]), !, fail.

symbol(Symbol) --> (simplesymbol(Symbol) -> [] ; asciicomment(Symbol)).
simplesymbol(Symbol) --> single_symbol(Start), symbols_or_digits(Rest), {atom_codes(Symbol,[Start|Rest])}.
single_symbol(S) --> [S], {member(S,"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ+-/*=%?!.$_~&^<>@")}.
single_symbol_or_digit(S) --> single_symbol(S) ; digit(S).
symbols_or_digits([H|T]) --> single_symbol_or_digit(H), symbols_or_digits(T).
symbols_or_digits([]) --> "".

% was asciicomment(string(Symbol)) --> ...
asciicomment(Symbol) --> "|", any_chars_but_pipe(Codes), "|", {atom_codes(Symbol,Codes)}.

any_chars_but_pipe([C|T]) --> [C], {C \= 124}, any_chars_but_pipe(T).
any_chars_but_pipe([]) --> "".

any_chars_but_newline([C|T]) --> [C], {C \= 10}, any_chars_but_newline(T).
any_chars_but_newline([]) --> "".

attribute(attribute(A,Value)) --> keyword(A), real_ws, attribute_value(Value).
attribute(attribute(A)) --> keyword(A).

attribute_value(Value) --> symbol(Value).
attribute_value(Value) --> spec_constant(Value).
attribute_value(Value) --> open_paren, at_least_once(sexpr,Value), ")".

numeral(0) --> "0".
numeral(N) --> digit_no_zero(D1), multiple_times_no_whitespace(digit,D), {number_codes(N,[D1|D])}.

decimal_numeral(D) --> numeral(D1), ".", numeral(D2),
                       {number_codes(D1,DC1), number_codes(D2,DC2),
                        append([DC1,".",DC2],Codes),
                        number_codes(D,Codes)}.

digit(D) --> [D], {[D]="0"} ; digit_no_zero(D).
digit_no_zero(D) --> [D], {member(D,"123456789")}.

smt_sort(sort(S)) --> identifier(S).
smt_sort(sort(S)) --> numeral(S). % not yet supported in Translation, what does it mean?
smt_sort(sort('BitVec',[Length])) --> "(_ BitVec ", numeral(Length), ")".
smt_sort(sort(S,Params)) --> open_paren, identifier(S), ws, !,
                              at_least_once(smt_sort,Params), close_paren(sort).
% like smt_sort, but throw error message:
must_be_smt_sort(T) --> smt_sort(T),!.
must_be_smt_sort(_) --> err_message(sort).

sorted_var(svar(Name,Sort)) --> open_paren, symbol(Name), ws, smt_sort(Sort), ")".



% Definizione delle operazioni (_ nat2bv m) e (_ int2bv m)
term(nat2bv(M, N)) --> "((_ nat2bv", ws, numeral(M), ")", ws, must_be_term(N), ")".
term(int2bv(M, N)) --> "((_ int2bv", ws, numeral(M), ")", ws, must_be_term(N), ")".


term(let(Bindings,Term)) -->
  "(let", ws, !, open_paren, at_least_once(binding,Bindings), ")", ws, !, must_be_term(Term),  !, close_paren(let).
term(forall(Vars,Term)) -->
   "(forall", ws, !, open_paren, at_least_once(sorted_var,Vars), ")", ws, !, must_be_term(Term), !, close_paren(forall).
term(exists(Vars,Term)) -->
   "(exists", ws, !, open_paren, at_least_once(sorted_var,Vars), ")", ws, !, must_be_term(Term), !,  close_paren(exists).
term(T) --> spec_constant(T),!.
term(T) --> qual_identifier(T),!.
term(attributed_term(Term,Attributes)) --> open_paren, "!", ws, !,
     must_be_term(Term), ws, !,
     at_least_once(attribute,Attributes), close_paren(attributed_term).

term(id_term(Id,Terms)) --> open_paren, qual_identifier(Id), ws, !, at_least_once(term,Terms), close_paren(id_term).



% term which raises error if it cannot be found
must_be_term(T) --> term(T),!.
must_be_term(_) --> err_message(term).

binding(bind(Symbol,Term)) --> open_paren, must_be_symbol(Symbol), ws, !, must_be_term(Term), close_paren(bind).
% binding which raises error if it cannot be found
must_be_symbol(T) --> symbol(T),!.
must_be_symbol(_) --> err_message(symbol).




qual_identifier(id(Id)) --> identifier(Id).
%as const
qual_identifier(id(as_const, Sort)) --> 
    "(as", ws, "const", ws, smt_sort(Sort), ")".

qual_identifier(id(Id,Sort)) --> "(as ", ws, !, identifier(Id), ws, smt_sort(Sort), ")".
qual_identifier(id(sign_extend(Parameter))) --> "(_ sign_extend ", !, numeral(Parameter), ")".
qual_identifier(id(zero_extend(Parameter))) --> "(_ zero_extend ", !, numeral(Parameter), ")".
qual_identifier(id(extract(P1,P2))) --> "(_ extract ", !, numeral(P1), ws, numeral(P2), ")".




identifier(Id) --> symbol(Id).
%identifier(id_num(Id,Num)) --> open_paren, "_", symbol(Id), numeral(Num), ")".

keyword(KW) --> ":", symbols_or_digits(L), {atom_codes(KW,L)}.

sexpr(E) --> spec_constant(E).
sexpr(E) --> symbol(E).
sexpr(E) --> keyword(E).
sexpr(E) --> open_paren, multiple_times(sexpr,E), ")".

spec_constant(decimal(D)) --> decimal_numeral(D).
spec_constant(integer(I)) --> numeral(I).
spec_constant(string(S)) --> "\"", any_chars_but_quotations(SCodes), "\"", {atom_codes(S,SCodes)}.
spec_constant(bitvector(Val,Length)) --> "(_ bv", numeral(Val), " ", numeral(Length), ")".
spec_constant(bitvector(Binary)) --> "#b", binary_numbers(Binary).

binary_numbers([H|T]) --> binary_number(H), binary_numbers(T).
binary_numbers([N]) --> binary_number(N).
binary_number(0) --> "0".
binary_number(1) --> "1".

any_chars_but_quotations([C|T]) --> [C], {C \= 34}, any_chars_but_quotations(T).
% two quotations are allowed in smtlib 2.5
any_chars_but_quotations([C,C|T]) --> [C,C], {C = 34}, any_chars_but_quotations(T).
any_chars_but_quotations([]) --> "".

% whitespaces
ws --> " ", !, ws.
ws --> [9], !, ws. % tab
ws --> newline, !, ws.
ws --> "".

real_ws --> " ", !, ws.
real_ws --> [9], !, ws.
real_ws --> newline, ws.

