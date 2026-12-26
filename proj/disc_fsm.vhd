
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;
use work.wisdom_package.all;    -- adotar os mesmos tipos declarados no projeto do wisdom circuit   


ENTITY disc_fsm IS
PORT (
	rst					: IN  STD_LOGIC;
	clk					: IN  STD_LOGIC;
	start_step      	: IN  STD_LOGIC;		-- fornecido pelo base-circuit (iniciar iteração)										
	cnt_rdy				: IN  STD_LOGIC;		-- fornecido pelo step_counter (indica que o contador do discípulo terminou baseado na velocidade escolhida).								
	go_disc             : IN  STD_LOGIC;		-- fornecido pelo referee (sincronização de passo)
	duo_formed          : IN  STD_LOGIC;		-- fornecido pelo referee (encontro detectado)
	guru_right_behind   : IN  STD_LOGIC;		-- fornecido pelo referee (condição especial em que o discipulo chega na linha 0 e o guru está "logo atrás")
	end_of_disc			: IN STD_LOGIC;			-- fornecido pelo datapath/coll_ovf_disc (indica se o discípulo alcançou a linha 0 do tabuleiro)
	disc_wr_en 		 	: OUT STD_LOGIC;		-- habilita a escrita na memória
	cg_sel				: OUT CODE;				-- seleciona o status a ser escrito na memória (BLANK, DISC, DUO)
	ng_cte_incr			: OUT STD_LOGIC;		-- escolhe entre número aleatório (0) ou incremento (1) (--> num_gen)
	alu_ctrl			: OUT STD_LOGIC;		-- ativa a ALU para calcular a próxima posição. (--> alu)
	rb_disc_en			: OUT STD_LOGIC;		-- habilita o registrador da posição atual do discípulo (--> reg_bank)
	rb_disc_prev_en		: OUT STD_LOGIC;		-- habilita o registrador da posição anterior do discípulo (--> reg_bank)
	reg_out_sel			: OUT RB_SEL			-- seleciona a saída do registrador: DISC_OUT ou DISC_PREV_OUT (--> reg_bank)

);
END disc_fsm;

ARCHITECTURE arch OF disc_fsm IS
	TYPE state_type IS (START,RAND,WRITE_RAND,WAIT_CONT_DISC,INCR,CHECK_LAST,CHECK_DUO,WRITE_DUO,WRITE_DISC,CLEAR_PREV,CHECK_BEHIND_DUO,LAST,LAST_WITH_GURU);  -- veja quantos estados hah no seu projeto
	SIGNAL state, next_state : state_type;
	
BEGIN
	SEQ: PROCESS (rst, clk)
	BEGIN
		IF (rst='1') THEN
			state <= START;
		ELSIF Rising_Edge(clk) THEN
			state <= next_state;
		END IF;
	END PROCESS SEQ;
	COMB: PROCESS (start_step,cnt_rdy,go_disc,guru_right_behind,duo_formed,end_of_disc,state) 
	BEGIN
		CASE state IS

	 WHEN START =>
	 IF ( start_step = '1') THEN
		 next_state <= RAND;
	 ELSE 
		 next_state <= START;
	 END IF;
	 
 WHEN RAND =>
	 next_state <= WRITE_RAND;
	 
 WHEN WRITE_RAND =>
	 next_state <= WAIT_CONT_DISC;

 WHEN WAIT_CONT_DISC =>
	 IF ( cnt_rdy = '1') THEN
		 next_state <= INCR;
	 ELSE 
		 next_state <= WAIT_CONT_DISC;
	 END IF;
	 
 WHEN INCR =>
	 next_state <= CHECK_LAST;
	 
 WHEN CHECK_LAST => 
	 IF ( go_disc = '1' and end_of_disc = '0') THEN
		 next_state <= CHECK_DUO;
	 ELSIF (go_disc = '1' and end_of_disc = '1') THEN
		 next_state <= CHECK_BEHIND_DUO;
	 ELSE 
		 next_state <= CHECK_LAST;
	 END IF;
	 
 WHEN CHECK_DUO => 
	 IF ( duo_formed = '1') THEN
		 next_state <= WRITE_DUO;
	 ELSE 
		 next_state <= WRITE_DISC;
	 END IF;
 
 WHEN WRITE_DUO =>
	 next_state <= CLEAR_PREV;
	 
 WHEN WRITE_DISC =>
	 next_state <= CLEAR_PREV;
	 
 WHEN CLEAR_PREV =>
	 next_state <= WAIT_CONT_DISC;
	 
 WHEN CHECK_BEHIND_DUO => 
	 IF ( guru_right_behind = '1' or duo_formed = '1') THEN
		 next_state <= LAST_WITH_GURU;
	 ELSE 
		 next_state <= LAST;
	 END IF;
 
 WHEN LAST_WITH_GURU =>
	 next_state <= START;
	 
 WHEN LAST =>
	 next_state <= START;
	 
END CASE;
END PROCESS COMB;

	-----------------------L�gica Combinacional saidas---------------------
	SAI: PROCESS (state)
	BEGIN
		CASE state IS
			WHEN START =>								disc_wr_en 		 	<= '0';
														cg_sel				<= BLANK;
														ng_cte_incr			<= '0';
														alu_ctrl			<= '0' ;
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;
														
			WHEN RAND =>								disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '0'; 
														alu_ctrl			<= '0' ;
														rb_disc_en			<= '1';
														rb_disc_prev_en		<= '1';
														reg_out_sel			<= DISC_OUT;
	
			WHEN WRITE_RAND =>							disc_wr_en 		 	<= '1';
														cg_sel				<= DISC;
														ng_cte_incr			<= '0';
														alu_ctrl			<= '0' ;
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;
													
			WHEN WAIT_CONT_DISC =>						disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '0';
														alu_ctrl			<= '0' ;
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;
														
			WHEN INCR =>								disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '1'; 
														alu_ctrl			<= '1' ;
														rb_disc_en			<= '1';
														rb_disc_prev_en		<= '1';
														reg_out_sel			<= DISC_OUT;
															

			WHEN CHECK_LAST =>							disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;

			WHEN CHECK_DUO =>							disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;	
														
			WHEN WRITE_DUO =>							disc_wr_en 		 	<= '1';
														cg_sel				<= DUO;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;
			
			WHEN WRITE_DISC =>							disc_wr_en 		 	<= '1';
														cg_sel				<= DISC;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;

			WHEN CLEAR_PREV =>							disc_wr_en 		 	<= '1';
														cg_sel				<= BLANK;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1';
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_PREV_OUT;

			WHEN CHECK_BEHIND_DUO =>					disc_wr_en 		 	<= '0';
														cg_sel				<= DISC;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_OUT;

			WHEN LAST_WITH_GURU =>						disc_wr_en 		 	<= '0'; 
														cg_sel				<= BLANK;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_PREV_OUT;

			WHEN LAST =>								disc_wr_en 		 	<= '1'; 
														cg_sel				<= BLANK;
														ng_cte_incr			<= '1';
														alu_ctrl			<= '1'; 
														rb_disc_en			<= '0';
														rb_disc_prev_en		<= '0';
														reg_out_sel			<= DISC_PREV_OUT;

			
		END CASE;
	END PROCESS SAI;

END arch;