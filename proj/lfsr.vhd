library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity lfsr is
    port (
        clk : in std_logic;
        reset : in std_logic;
        q : out std_logic_vector(11 downto 0)
    );
end entity;

architecture behavioral of lfsr is

    signal grau : std_logic_vector(11 downto 0);
    signal sem_xor : std_logic_vector(11 downto 0);
    signal com_xor : std_logic_vector(11 downto 0);

    component d_reg
        generic (t_ff : time := 2 ns);
        port (
            clk : in std_logic;
            load : in std_logic;
            d : in std_logic;
            q : out std_logic
        );
    end component;

    component xor2
        port (
            x : in std_logic;
            y : in std_logic;
            z : out std_logic
        );
    end component;


	component orw IS
	PORT( x, y: IN STD_LOGIC;
		    z: OUT STD_LOGIC);
	END component;


begin

    dff_generate: for i in 0 to 11 generate
        dff_inst : d_reg
            generic map (t_ff => 4 ns)
            port map (clk, '1', com_xor(i), grau(i));
    end generate;

    or_generate: for i in 0 to 11 generate
        or_inst : orw
            port map (reset, sem_xor(i), com_xor(i));
    end generate;
    sem_xor(0) <= grau(11); 
    sem_xor(3) <= grau(1); 
    sem_xor(5) <= grau(4);
    sem_xor(8) <= grau(7);
    sem_xor(9) <= grau(9);
    sem_xor(11) <= grau(10);

    xor_generate: for i in 1 to 11 generate
        tap_check: if (i = 1) or (i = 2) or (i = 4) or (i = 6) or (i = 7) or (i = 10) generate
            xor_inst : xor2
                port map (grau(i - 1), grau(11), sem_xor(i));
        end generate;
    end generate xor_generate;
    
    q <= grau;

end architecture;