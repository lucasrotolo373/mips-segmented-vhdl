library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.all;

entity processor is
port(
	Clk         : in  std_logic;
	Reset       : in  std_logic;
	-- Instruction memory
	I_Addr      : out std_logic_vector(31 downto 0);
	I_RdStb     : out std_logic;
	I_WrStb     : out std_logic;
	I_DataOut   : out std_logic_vector(31 downto 0);
	I_DataIn    : in  std_logic_vector(31 downto 0);
	-- Data memory
	D_Addr      : out std_logic_vector(31 downto 0);
	D_RdStb     : out std_logic;
	D_WrStb     : out std_logic;
	D_DataOut   : out std_logic_vector(31 downto 0);
	D_DataIn    : in  std_logic_vector(31 downto 0)
);
end processor;

architecture processor_arq of processor is 

-- Declaraciones etapa IF
signal pc: std_logic_vector(31 downto 0);
signal next_pc: std_logic_vector(31 downto 0);
signal pc_4: std_logic_vector(31 downto 0);
signal instruccion: std_logic_vector(31 downto 0);



-- Declaraciones etapa ID
signal ID_pc_4: std_logic_vector(31 downto 0);
signal ID_instruccion: std_logic_vector(31 downto 0);
signal ID_sign_extend: std_logic_vector(31 downto 0);
signal ID_data1_rd: std_logic_vector(31 downto 0);
signal ID_data2_rd: std_logic_vector(31 downto 0);
signal ID_RegDst: std_logic;
signal ID_ALUSrc: std_logic;
signal ID_MemtoReg: std_logic;
signal ID_RegWrite: std_logic;
signal ID_MemRead: std_logic;
signal ID_MemWrite: std_logic;
signal ID_Branch: std_logic;
signal ID_Branch_NQ: std_logic;
signal ID_AluOp: std_logic_vector(1 downto 0);

-- Declaraciones etapa EX
signal EX_sign_extend: std_logic_vector(31 downto 0);
signal EX_data1_rd: std_logic_vector(31 downto 0);
signal EX_data2_rd: std_logic_vector(31 downto 0);
signal EX_pc_4: std_logic_vector(31 downto 0);  
signal EX_rd: std_logic_vector(4 downto 0);
signal EX_rt: std_logic_vector(4 downto 0);
signal EX_RegDst: std_logic;
signal EX_ALUSrc: std_logic;
signal EX_MemtoReg: std_logic;
signal EX_RegWrite: std_logic;
signal EX_MemRead: std_logic;
signal EX_MemWrite: std_logic;
signal EX_Branch: std_logic;
signal EX_Branch_NQ: std_logic;
signal EX_AluOp: std_logic_vector(1 downto 0);
signal EX_add_result: std_logic_vector(31 downto 0);
signal EX_alu_b: std_logic_vector(31 downto 0);
signal EX_control: std_logic_vector(2 downto 0);
signal EX_zero: std_logic;
signal EX_alu_result: std_logic_vector(31 downto 0);
signal EX_reg_wr: std_logic_vector(4 downto 0);
signal EX_aux: std_logic_vector(7 downto 0);
signal EX_sign_extend2: std_logic_vector(31 downto 0);

-- Declaraciones etapa MEM
signal MEM_pc_branch: std_logic_vector(31 downto 0);
signal MEM_data2_rd: std_logic_vector(31 downto 0);
signal MEM_reg_wr: std_logic_vector(4 downto 0);
signal MEM_alu_result: std_logic_vector(31 downto 0);
signal MEM_zero: std_logic; 
signal MEM_add_result: std_logic_vector(31 downto 0); 
signal MEM_MemWrite: std_logic;
signal MEM_MemRead: std_logic;
signal MEM_Branch: std_logic;
signal MEM_Branch_NQ: std_logic;
signal MEM_RegWrite: std_logic;
signal MEM_pc_src: std_logic;
signal MEM_MemtoReg: std_logic;


-- Declaraciones etapa WB
signal WB_data_wr: std_logic_vector(31 downto 0);
signal WB_reg_wr: std_logic_vector(4 downto 0);
signal WB_RegWrite: std_logic;
signal WB_MemtoReg: std_logic;
signal WB_alu_result: std_logic_vector(31 downto 0);
signal WB_Read_data: std_logic_vector(31 downto 0);



-- DECLARACION DE COMPONENTES---------------------
component bancoReg 
port(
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
end component;

component alu 
port(

	a: 			in std_logic_vector(31 downto 0);
    b: 			in std_logic_vector(31 downto 0);
    control: 	in std_logic_vector(2 downto 0);
    zero:		out std_logic;
    s:			out std_logic_vector(31 downto 0)
);
end component;

begin
-- INSTANCIACION DEL BANCO DE REGISTROS----------
Banco_Registros: bancoReg port map(
    	clk => Clk,
        rst => Reset,
        wr => WB_RegWrite,
        reg1_rd => ID_instruccion(25 downto 21),
        reg2_rd => ID_instruccion(20 downto 16),
        reg_wr => WB_reg_wr,
        data_wr => WB_data_wr,
        data1_rd => ID_data1_rd,
        data2_rd => ID_data2_rd
     );
     
-- INSTANCIACION DE ALU -------------------------
ALU1: alu port map(
    	a => EX_data1_rd,
        b => EX_alu_b, 
        control => EX_control,
        zero => EX_zero,
        s => EX_alu_result
	);

-----------------Etapa IF------------------------

-- Mux con salida next_pc------------------------
next_pc <= pc_4 when MEM_pc_src = '0' else MEM_pc_branch;

-- Registro PC ----------------------------------
process (Clk, Reset) begin
	if (Reset = '1') then
    	pc <= (others => '0');
    else if (Clk'event and Clk = '1') then
    	pc <= next_pc;
   	end if;
    end if;
end process;

--Suma +4 para siguiente instruccion-------------
pc_4 <= pc + 4;

-- Instrucciones de Memoria----------------------
I_Addr <= pc;
I_DataOut <= (others => '0');
I_RdStb <= '1';
I_WrStb <= '0';

-- Salida de MEM INSTRUCTION---------------------
instruccion <= I_DataIn;

-- Regristro IF/ID-------------------------------
process (Clk, Reset) begin
	if (Reset = '1') then
    	ID_pc_4 <= (others => '0');
        ID_instruccion <= (others => '0');
    else if (Clk'event and Clk ='1') then
    	ID_pc_4 <= pc_4;
        ID_instruccion <= instruccion;
    end if;
    end if;
end process;

--------------------Etapa ID---------------------

-- signo extendido-------------------------------
ID_sign_extend <= x"FFFF" & ID_instruccion(15 downto 0) when ID_instruccion(15) = '1' else x"0000" & ID_instruccion(15 downto 0);

-- Registro ID/EX--------------------------------
process (Clk, Reset) begin
	if (Reset = '1') then
    	EX_sign_extend <= (others => '0');
        EX_data1_rd <= (others => '0');
        EX_data2_rd <= (others => '0');
        EX_pc_4 <= (others => '0');
        EX_rd <= (others => '0');
        EX_rt <= (others => '0');
        EX_RegDst <= '0';
		EX_ALUSrc <= '0';
		EX_MemtoReg <= '0';
		EX_RegWrite <= '0';
		EX_MemRead <= '0';
		EX_MemWrite <= '0';
		EX_Branch <= '0';
        EX_Branch_NQ <= '0';
		EX_AluOp <= (others => '0');
    else if (Clk'event and Clk ='1') then
    	EX_sign_extend <= ID_sign_extend;
        EX_data1_rd <= ID_data1_rd;
        EX_data2_rd <= ID_data2_rd;
        EX_pc_4 <= ID_pc_4;
        EX_rd <= ID_instruccion(20 downto 16);
        EX_rt <= ID_instruccion(15 downto 11);
        EX_RegDst <= ID_RegDst;
		EX_ALUSrc <= ID_ALUSrc;
		EX_MemtoReg <= ID_MemtoReg;
		EX_RegWrite <= ID_RegWrite;
		EX_MemRead <= ID_MemRead;
		EX_MemWrite <= ID_MemWrite;
		EX_Branch <= ID_Branch;
        EX_Branch_NQ <= ID_Branch_NQ;
		EX_AluOp <= ID_AluOp;
    end if;
    end if;
end process;

-- Unidad de Control-----------------------------
process (ID_instruccion) begin
    	case ID_instruccion(31 downto 26) is
        	when "000000" => 
            		ID_RegDst <= '1';
					ID_ALUSrc <= '0';
                    ID_MemtoReg <= '0';
                    ID_RegWrite <= '1';
                    ID_MemRead <= '0';
                    ID_MemWrite <= '0';
                    ID_Branch <= '0';
                    ID_Branch_NQ <= '0';
                    ID_AluOp <= "10";
            when "100011" =>
            		ID_RegDst <= '0';
					ID_ALUSrc <= '1';
                    ID_MemtoReg <= '1';
                    ID_RegWrite <= '1';
                    ID_MemRead <= '1';
                    ID_MemWrite <= '0';
                    ID_Branch <= '0';
                    ID_Branch_NQ <= '0';
                    ID_AluOp <= "00"; 
            when "101011" =>
            		ID_RegDst <= '0';
					ID_ALUSrc <= '1';
                    ID_MemtoReg <= '0';
                    ID_RegWrite <= '0';
                    ID_MemRead <= '0';
                    ID_MemWrite <= '1';
                    ID_Branch <= '0';
                    ID_Branch_NQ <= '0';
                    ID_AluOp <= "00";
			when "000100" =>
            		ID_RegDst <= '0';
					ID_ALUSrc <= '0';
                    ID_MemtoReg <= '0';
                    ID_RegWrite <= '0';
                    ID_MemRead <= '0';
                    ID_MemWrite <= '0';
                    ID_Branch <= '1';
                    ID_Branch_NQ <= '0';
                    ID_AluOp <= "01";
            when "000101" => 
            		ID_RegDst <= '0';
					ID_ALUSrc <= '0';
                    ID_MemtoReg <= '0';
                    ID_RegWrite <= '0';
                    ID_MemRead <= '0';
                    ID_MemWrite <= '0';
                    ID_Branch <= '0';
                    ID_Branch_NQ <= '1';
                    ID_AluOp <= "01";
            when others =>
            		ID_RegDst <= '0';
					ID_ALUSrc <= '0';
                    ID_MemtoReg <= '0';
                    ID_RegWrite <= '1';
                    ID_MemRead <= '0';
                    ID_MemWrite <= '0';
                    ID_Branch <= '0';
                    ID_Branch_NQ <= '0';
                    ID_AluOp <= "11";
	end case;
end process;

------------------- Etapa EX ---------------------

-- Calculo de direccion de salto------------------
EX_sign_extend2 <= EX_sign_extend(31 downto 2) & "00";
EX_add_result <= EX_pc_4 + EX_sign_extend2;


-- Mux ALU----------------------------------------
EX_alu_b <= EX_data2_rd when EX_ALUSrc = '0' else EX_sign_extend2;

-- Mux de abajo EX--------------------------------
EX_reg_wr <= EX_rd when EX_RegDst = '0' else EX_rt; 


-- ALU CONTROL------------------------------------
process (EX_AluOp, EX_sign_extend) begin
    if (EX_AluOp = "00") then
        EX_control <= "010";
    elsif (EX_AluOp(1) = '1') then
        if (EX_sign_extend(3 downto 0) = "0000") then
            EX_control <= "010";
        elsif (EX_sign_extend(3 downto 0) = "0010") then
            EX_control <= "110";
        elsif (EX_sign_extend(3 downto 0) = "0100") then
            EX_control <= "000";
        elsif (EX_sign_extend(3 downto 0) = "0101") then
            EX_control <= "001";
        elsif (EX_sign_extend(3 downto 0) = "1010") then
            EX_control <= "111";
        elsif (EX_sign_extend(3 downto 0) = "1111") then
            if (EX_AluOp(0) = '1') then
                EX_control <= "100";
            else
                EX_control <= "110";
            end if;
        elsif (EX_AluOp(0) = '1') then
            EX_control <= "110";
        else
            EX_control <= "010"; -- default: ADD
        end if;
    else
        EX_control <= "010"; -- default: ADD
    end if;
end process;

--Registro EX/MEM----------------------------------
process (Clk, Reset) begin
	if (Reset = '1') then
    	MEM_data2_rd <= (others => '0');
        MEM_reg_wr <= (others => '0');
        MEM_alu_result <= (others => '0');
        MEM_zero <= '0';
        MEM_pc_branch <= (others => '0');
        MEM_MemWrite <= '0';
        MEM_MemRead <= '0';
        MEM_Branch <= '0';
        MEM_Branch_NQ <= '0';
        MEM_RegWrite <= '0';
        MEM_MemtoReg <= '0';
    else if (Clk'event and Clk ='1') then
    	MEM_data2_rd <= EX_data2_rd;
        MEM_reg_wr <= EX_reg_wr; -- sale del mux de abajo
        MEM_alu_result <= EX_alu_result;
        MEM_zero <= EX_zero;
        MEM_pc_branch <= EX_add_result;--mem_pc_branch vahastaetapa if
        MEM_MemWrite <= EX_MemWrite;
        MEM_MemRead <= EX_MemRead;
        MEM_Branch <= EX_Branch;
        MEM_Branch_NQ <= EX_Branch_NQ;
        MEM_RegWrite <= EX_RegWrite;
        MEM_MemtoReg <= EX_MemtoReg;
    end if;
    end if;
end process;

------------------- Etapa MEM ---------------------

-- Memoria de Datos--------------------------------
D_Addr <= MEM_alu_result;
D_DataOut <= MEM_data2_rd;
D_RdStb <= MEM_MemRead;
D_WrStb <= MEM_MemWrite;

-- AND BRANCH--------------------------------------
MEM_pc_src <= (MEM_zero and MEM_Branch) or ((not MEM_zero) and MEM_Branch_NQ);

--Registro MEM/WB----------------------------------
process (Clk, Reset) begin
	if(Reset = '1') then
    	WB_reg_wr <= (others => '0');
        WB_alu_result <= (others => '0');
        WB_Read_data <= (others => '0');
        WB_RegWrite <= '0';
        WB_MemtoReg <= '0';
    else if (Clk'event and Clk ='1') then
		WB_reg_wr <= MEM_reg_wr;
		WB_alu_result <= MEM_alu_result;
		WB_Read_data <= D_DataIn;
		WB_RegWrite <= MEM_RegWrite;
        WB_MemtoReg <= MEM_MemtoReg;
    end if;
	end if;
end process;


------------------- Etapa WB ---------------------

-- MUX ultimo-------------------------------------
WB_data_wr <= WB_alu_result when WB_MemtoReg = '0' else WB_Read_data;

end processor_arq;
