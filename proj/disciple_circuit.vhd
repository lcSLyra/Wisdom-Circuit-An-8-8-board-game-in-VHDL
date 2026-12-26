
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;
use work.wisdom_package.all;    -- adotar os mesmos tipos declarados no projeto do wisdom circuit   


ENTITY disciple_circuit IS
	GENERIC (WIDTH	: NATURAL := 8);
	PORT 	( 
		
			clock							: in  STD_LOGIC;						
			reset							: in  STD_LOGIC;						
			cnt_disc_rdy				: in  STD_LOGIC;	
			start_step     			: in  STD_LOGIC;	
			go_disc           		: in  STD_LOGIC;
			
			duo_formed        		: in  STD_LOGIC;
			guru_right_behind  		: in  STD_LOGIC;
			
			end_of_disciple			: out STD_LOGIC;
			disc_wr_en 		 			: out STD_LOGIC;
			disc_data       			: out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
			disc_address_to_mem     : out STD_LOGIC_VECTOR(WIDTH-3 downto 0);
			disc_address       		: out STD_LOGIC_VECTOR(WIDTH-3 downto 0);
			disc_address_prev  		: out STD_LOGIC_VECTOR(WIDTH-3 downto 0)
			);
END disciple_circuit;

ARCHITECTURE structure OF disciple_circuit IS

COMPONENT disc_control IS
	PORT (
		clock				: in  STD_LOGIC;						
		reset				: in  STD_LOGIC;						
	    cnt_disc_rdy		: in  STD_LOGIC;					
	    start_step     		: in  STD_LOGIC;					
		go_disc             : in  STD_LOGIC;
		duo_formed          : in  STD_LOGIC;
		guru_right_behind   : in  STD_LOGIC;
		end_of_disc			: in STD_LOGIC;
		disc_wr_en 		 	: out STD_LOGIC;
		cg_sel				: out CODE;
		ng_cte_incr			: out STD_LOGIC;
		alu_ctrl			: out STD_LOGIC;
		rb_disc_en			: out STD_LOGIC;
		rb_disc_prev_en		: out STD_LOGIC;
		reg_out_sel			: out RB_SEL
	
	);
END COMPONENT;
	
COMPONENT disc_datapath is 
generic
(
WIDTH		: NATURAL	:= 8
);

port
(
	clk			   	    : in STD_LOGIC;											--from system
	res				  	: in  STD_LOGIC;										   --from system
	cg_sel				: in CODE;
	ng_cte_incr			: in STD_LOGIC;
	alu_ctrl			: in STD_LOGIC;
	rb_disc_en			: in STD_LOGIC;
	rb_disc_prev_en		: in STD_LOGIC;
	reg_out_sel			: in RB_SEL;
	duo_formed			: in STD_LOGIC;
	disc_address_2_mem	: out STD_LOGIC_VECTOR(5 downto 0);
	disc_data			: out STD_LOGIC_VECTOR(WIDTH-1 downto 0); 
	end_of_disc			: out STD_LOGIC;
	disc_addr_prev	    : out STD_LOGIC_VECTOR(5 downto 0);
	disc_addr		    : out STD_LOGIC_VECTOR(5 downto 0)
);
	
end COMPONENT;


	SIGNAL clk_s			: STD_LOGIC;
	SIGNAL rst_s			: STD_LOGIC;
	SIGNAL end_of_disc_s	: STD_LOGIC;
	SIGNAL duo_formed_s		: STD_LOGIC;
	SIGNAL cg_sel_s 		: CODE;
	SIGNAL reg_out_sel_s 	: RB_SEL;
	SIGNAL ng_cte_incr_s	: STD_LOGIC;
	SIGNAL alu_ctrl_s		: STD_LOGIC;
	SIGNAL rb_disc_en_s		: STD_LOGIC;
	SIGNAL rb_disc_prev_en_s: STD_LOGIC;
BEGIN

	
	control: disc_control  PORT MAP(	
				clock				=> clk_s,
				reset				=> rst_s,
				cnt_disc_rdy		=> cnt_disc_rdy,
				start_step			=> start_step,
				go_disc				=> go_disc,
				duo_formed			=> duo_formed_s,
				guru_right_behind	=> guru_right_behind,
				end_of_disc			=> end_of_disc_s,
				disc_wr_en			=> disc_wr_en,
				cg_sel				=> cg_sel_s,
				ng_cte_incr			=> ng_cte_incr_s,
				alu_ctrl			=> alu_ctrl_s,
				rb_disc_en			=> rb_disc_en_s,
				rb_disc_prev_en		=> rb_disc_prev_en_s,
				reg_out_sel			=> reg_out_sel_s);
	
	
	data: disc_datapath GENERIC MAP (
					WIDTH )
				PORT MAP (
					clk					=> clk_s,
					res					=> rst_s,
					cg_sel				=> cg_sel_s,
					ng_cte_incr			=> ng_cte_incr_s,
					alu_ctrl			=> alu_ctrl_s,
					rb_disc_en			=> rb_disc_en_s,
					rb_disc_prev_en		=> rb_disc_prev_en_s,
					reg_out_sel			=> reg_out_sel_s,
					duo_formed			=> duo_formed_s,
					disc_address_2_mem		=> disc_address_to_mem,
					disc_data			=> disc_data,
					end_of_disc			=> end_of_disc_s,
					disc_addr_prev		=> disc_address_prev,
					disc_addr			=> disc_address);


	clk_s <= clock;
	rst_s <= reset;
	duo_formed_s <= duo_formed;
	end_of_disciple <= end_of_disc_s;
					
					
					
END structure;
