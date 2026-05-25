-- Codigo de la ALU
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_arith.all;
use IEEE.std_logic_signed.all;

entity alu is port(

	a: 			in std_logic_vector(31 downto 0);
    b: 			in std_logic_vector(31 downto 0);
    control: 	in std_logic_vector(2 downto 0);
    zero:		out std_logic;
    s:			out std_logic_vector(31 downto 0)
);
end alu;

architecture Comportamiento of alu is

signal s_tmp:std_logic_vector(31 downto 0);

begin

	alu: process(a, b, control)
    begin
    	case control is
        	when "000" => s_tmp <= a and b;
            when "001" => s_tmp <= a or b;
            when "010" => s_tmp <= a + b;
            when "110" => s_tmp <= a - b;
            when "111" =>
            	if(a<b) then
                	s_tmp <= x"00000001";
                else
                	s_tmp <= x"00000000";
                end if;
			when "100" => s_tmp <= b(15 downto 0) & x"0000";
            when others => s_tmp <= a;
		end case;
	end process;
    
    s <= s_tmp;
    
    flagzero: process(s_tmp)
    begin
    	if(s_tmp = 0) then 
        	zero <= '1';
        else
        	zero <= '0';
        end if;
	end process;
  
end Comportamiento;

