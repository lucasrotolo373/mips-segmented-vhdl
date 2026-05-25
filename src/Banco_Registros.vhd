-- BANCO DE REGISTRO


LIBRARY IEEE;
    USE IEEE.STD_LOGIC_1164.ALL;
    USE IEEE.STD_LOGIC_UNSIGNED.ALL;

entity bancoReg is port (
       clk: in std_logic;
       rst: in std_logic;
       wr: in std_logic;
       reg1_rd: in std_logic_vector(4 downto 0);
       reg2_rd: in std_logic_vector(4 downto 0);
       reg_wr: in std_logic_vector(4 downto 0);
       data_wr: in std_logic_vector(31 downto 0);
       data1_rd: out std_logic_vector(31 downto 0);
       data2_rd: out std_logic_vector(31 downto 0)     
       );
end entity;


architecture Comportamiento of bancoReg is

type mem is array (31 downto 0) of std_logic_vector(31 downto 0);

signal memory: mem;

begin

	process (clk, rst)
    begin
    	if (rst = '1') then
        	memory <= (others =>x"00000000");
        else if (clk'event and clk = '0') then
        	if (wr = '1') then
            	memory(conv_integer(reg_wr)) <= data_wr;
            end if;
        end if;
        end if;
    end process;
    
    data1_rd <= x"00000000" when reg1_rd = "00000" else 						memory(conv_integer(reg1_rd));
	
    data2_rd <= x"00000000" when reg2_rd = "00000" else 						memory(conv_integer(reg2_rd));

end Comportamiento;