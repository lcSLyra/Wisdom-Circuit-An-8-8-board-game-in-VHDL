
Library IEEE;
use IEEE.STD_LOGIC_1164.all;

ENTITY orw IS
	GENERIC(t_or : time := 4 ns);
	PORT( x, y: IN STD_LOGIC;
		    z: OUT STD_LOGIC);
END orw;

ARCHITECTURE dataflow OF orw IS

BEGIN 
	z <= x OR y;
END dataflow;