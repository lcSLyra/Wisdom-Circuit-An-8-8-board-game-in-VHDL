library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity rand_num_disc is
	generic
	(
		width : natural := 8
	);
	port(
		clk : in std_logic;
        rst : in std_logic;
        q : out std_logic_vector(WIDTH-1 downto 0)
	);
end rand_num_disc;

architecture structural of rand_num_disc is
    COMPONENT lfsr
	port
	(
	clk : in std_logic;
   reset : in std_logic;
   q : out std_logic_vector(11 downto 0)	
	);
	END COMPONENT;

signal q_s	: STD_LOGIC_VECTOR (11 downto 0);
signal q2 : std_logic_vector (1 downto 0);
signal rst_s : std_logic;

begin
rst_s <= not rst;
    L0 : lfsr
	PORT MAP(clk,rst_s,q_s);
	
q2(0) <= q_s(0);
q2(1) <= q_s(1);
	q <=  (
		0 => q_s(0),
		1 => q_s(1),
		7 => '0',
		6 => '0',
		others => '1');

end structural;
