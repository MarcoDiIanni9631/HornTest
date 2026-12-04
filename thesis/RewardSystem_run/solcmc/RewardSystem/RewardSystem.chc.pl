% tx_fields: ['block.timestamp','block.number','msg.sender','msg.value','tx.origin']
:- pred interface_0_rewardsystem_68(int,int,int,int,int).
:- pred nondet_interface_1_rewardsystem_68(int,int,int,int,int,int,int,int).
:- pred summary_constructor_2_rewardsystem_68(int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred summary_3_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred summary_4_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_5_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_6_claimrewards_66_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_7_return_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_8_if_header_claimrewards_49_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_9_if_true_claimrewards_38_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_10_if_false_claimrewards_48_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_11_claimrewards_66_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_12_for_header_claimrewards_37_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_13_for_body_claimrewards_36_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_14_claimrewards_66_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_15_for_post_claimrewards_31_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_16_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_17_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred block_18_function_claimrewards__67_68(int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred contract_initializer_19_rewardsystem_68(int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred contract_initializer_entry_20_rewardsystem_68(int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred contract_initializer_after_init_21_rewardsystem_68(int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred implicit_constructor_entry_22_rewardsystem_68(int,int,int,int,int,int,int,int,int,int,int,int,int).
:- pred error_target_4.
:- pred error_target_5.
:- pred ff.
:- pred constr(int).
:- mode interface_0_rewardsystem_68(in,in,in,in,in).
:- mode nondet_interface_1_rewardsystem_68(in,in,in,in,in,in,in,in).
:- mode summary_constructor_2_rewardsystem_68(in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode summary_3_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode summary_4_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_5_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_6_claimrewards_66_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_7_return_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_8_if_header_claimrewards_49_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_9_if_true_claimrewards_38_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_10_if_false_claimrewards_48_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_11_claimrewards_66_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_12_for_header_claimrewards_37_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_13_for_body_claimrewards_36_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_14_claimrewards_66_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_15_for_post_claimrewards_31_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_16_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_17_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode block_18_function_claimrewards__67_68(in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode contract_initializer_19_rewardsystem_68(in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode contract_initializer_entry_20_rewardsystem_68(in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode contract_initializer_after_init_21_rewardsystem_68(in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode implicit_constructor_entry_22_rewardsystem_68(in,in,in,in,in,in,in,in,in,in,in,in,in).
:- mode constr(in).
:- query ff/0.
nondet_interface_1_rewardsystem_68(A,B,C,D,E,F,E,F):-constr(A=0).
nondet_interface_1_rewardsystem_68(A,B,C,D,E,F,G,H):-constr(I=0),nondet_interface_1_rewardsystem_68(I,B,C,D,E,F,J,K),summary_4_function_claimrewards__67_68(A,B,C,D,L,M,N,O,P,J,K,Q,G,H,R).
block_5_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr(true).
block_6_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((M=J,A=0,N=K,O=L)),block_5_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_8_if_header_claimrewards_49_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R>S,S=0,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=O,P=T,T=42,O>=0,O=<115792089237316195423570985008687907853269984665640564039457584007913129639935,Q=0,U=0)),block_6_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,U,Q).
block_9_if_true_claimrewards_38_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R=10,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=O,S<R)),block_8_if_header_claimrewards_49_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_10_if_false_claimrewards_48_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R=10,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=O,S>=R)),block_8_if_header_claimrewards_49_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_12_for_header_claimrewards_37_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((Q=R,R=0)),block_9_if_true_claimrewards_38_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,S).
block_13_for_body_claimrewards_36_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=O,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=Q,S<R)),block_12_for_header_claimrewards_37_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_14_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=O,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=Q,S>=R)),block_12_for_header_claimrewards_37_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_15_for_post_claimrewards_31_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((N=R,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=S+T,U>=0,U=<115792089237316195423570985008687907853269984665640564039457584007913129639935,U=S,T>=0,T=<115792089237316195423570985008687907853269984665640564039457584007913129639935,T=O)),block_13_for_body_claimrewards_36_68(A,B,C,D,E,F,G,H,I,J,K,L,M,S,O,P,Q).
block_12_for_header_claimrewards_37_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((Q=R+1,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=R,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=T)),block_15_for_post_claimrewards_31_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,T).
block_11_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr(true),block_14_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_11_claimrewards_66_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((N=R,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=S,T>=0,T=<115792089237316195423570985008687907853269984665640564039457584007913129639935,T=U,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=V+W,W>=0,W=<115792089237316195423570985008687907853269984665640564039457584007913129639935,W=X,X>=0,X=<115792089237316195423570985008687907853269984665640564039457584007913129639935,X=Y*Z,Z=2,Y>=0,Y=<115792089237316195423570985008687907853269984665640564039457584007913129639935,Y=O,V>=0,V=<115792089237316195423570985008687907853269984665640564039457584007913129639935,V=U)),block_10_if_false_claimrewards_48_68(A,B,C,D,E,F,G,H,I,J,K,L,M,U,O,P,Q).
block_16_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R=5,S>=0,S=<115792089237316195423570985008687907853269984665640564039457584007913129639935,S=N,S>=R,A=1)),block_11_claimrewards_66_68(T,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
summary_3_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O):-constr(true),block_16_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_17_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R<S,T=20,U>=0,U=<115792089237316195423570985008687907853269984665640564039457584007913129639935,U=P,P=V,V>=0,V=<115792089237316195423570985008687907853269984665640564039457584007913129639935,V=W,X>=0,X=<115792089237316195423570985008687907853269984665640564039457584007913129639935,X=Y,W=1042,Z=A1,S=5,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=N,U>=T,A=2)),block_11_claimrewards_66_68(A1,B,C,D,E,F,G,H,I,J,K,L,M,N,O,Y,Q).
summary_3_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O):-constr(true),block_17_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_7_return_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr((R<S,T<U,A=V,U=20,T>=0,T=<115792089237316195423570985008687907853269984665640564039457584007913129639935,T=P,P=W,W>=0,W=<115792089237316195423570985008687907853269984665640564039457584007913129639935,W=X,Y>=0,Y=<115792089237316195423570985008687907853269984665640564039457584007913129639935,Y=Z,X=1042,V=A1,S=5,R>=0,R=<115792089237316195423570985008687907853269984665640564039457584007913129639935,R=N)),block_11_claimrewards_66_68(A1,B,C,D,E,F,G,H,I,J,K,L,M,N,O,Z,Q).
summary_3_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O):-constr(A=0),block_7_return_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q).
block_18_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q):-constr(true).
summary_4_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,J,K,L,M,N,O):-constr((P>=H,F>=0,F=<115792089237316195423570985008687907853269984665640564039457584007913129639935,E>=0,E=<115792089237316195423570985008687907853269984665640564039457584007913129639935,G>=0,G=<1461501637330902918203684832716283019655932542975,H>=0,H=<115792089237316195423570985008687907853269984665640564039457584007913129639935,I>=0,I=<1461501637330902918203684832716283019655932542975,H=0,Q=J,R=0,S=K,T=L)),block_18_function_claimrewards__67_68(R,B,C,D,E,F,G,H,I,J,K,L,Q,S,T,U,V),summary_3_function_claimrewards__67_68(A,B,C,D,E,F,G,H,I,W,S,T,M,N,O).
contract_initializer_entry_20_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr((K=J,A=0,M=L)).
contract_initializer_after_init_21_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr(true),contract_initializer_entry_20_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M).
contract_initializer_19_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr(true),contract_initializer_after_init_21_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M).
implicit_constructor_entry_22_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr((K=J,A=0,M=L,M=0)).
summary_constructor_2_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr(A>0),implicit_constructor_entry_22_rewardsystem_68(N,B,C,D,E,F,G,H,I,J,O,L,P),contract_initializer_19_rewardsystem_68(A,B,C,D,E,F,G,H,I,O,K,P,M).
summary_constructor_2_rewardsystem_68(A,B,C,D,E,F,G,H,I,J,K,L,M):-constr(A=0),implicit_constructor_entry_22_rewardsystem_68(N,B,C,D,E,F,G,H,I,J,O,L,P),contract_initializer_19_rewardsystem_68(A,B,C,D,E,F,G,H,I,O,K,P,M).
interface_0_rewardsystem_68(A,B,C,D,E):-constr((F>=0,F=<115792089237316195423570985008687907853269984665640564039457584007913129639935,G>=0,G=<115792089237316195423570985008687907853269984665640564039457584007913129639935,H>=0,H=<1461501637330902918203684832716283019655932542975,I>=0,I=<115792089237316195423570985008687907853269984665640564039457584007913129639935,J>=0,J=<1461501637330902918203684832716283019655932542975,I=0,K=0)),summary_constructor_2_rewardsystem_68(K,A,B,C,G,F,H,I,J,L,D,M,E).
error_target_4:-constr(A=1),interface_0_rewardsystem_68(B,C,D,E,F),summary_4_function_claimrewards__67_68(A,B,C,D,G,H,I,J,K,E,F,L,M,N,O).
error_target_5:-constr(A=2),interface_0_rewardsystem_68(B,C,D,E,F),summary_4_function_claimrewards__67_68(A,B,C,D,G,H,I,J,K,E,F,L,M,N,O).
ff :- constr(true), error_target_4.
ff :- constr(true), error_target_5.
