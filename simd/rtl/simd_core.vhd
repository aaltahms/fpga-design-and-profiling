library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity simd_core is
    Port (
        instruction : in  STD_LOGIC_VECTOR(2 downto 0);
        iteration   : in  STD_LOGIC_VECTOR(2 downto 0);

        F1          : out STD_LOGIC_VECTOR(3 downto 0);
        F2          : out STD_LOGIC_VECTOR(3 downto 0)
    );
end simd_core;


architecture Structural of simd_core is

    --------------------------------------------------
    -- Shared ALU control signals
    --------------------------------------------------

    signal S1_sig    : STD_LOGIC;
    signal S0_sig    : STD_LOGIC;
    signal OpCin_sig : STD_LOGIC;


    --------------------------------------------------
    -- ALU #1 operands
    --------------------------------------------------

    signal A1_sig :
        STD_LOGIC_VECTOR(3 downto 0);

    signal B1_sig :
        STD_LOGIC_VECTOR(3 downto 0);


    --------------------------------------------------
    -- ALU #2 operands
    --------------------------------------------------

    signal A2_sig :
        STD_LOGIC_VECTOR(3 downto 0);

    signal B2_sig :
        STD_LOGIC_VECTOR(3 downto 0);


    --------------------------------------------------
    -- Carry outputs
    --------------------------------------------------

    signal Carry1 : STD_LOGIC;
    signal Carry2 : STD_LOGIC;

begin


    --------------------------------------------------
    -- CONTROL UNIT
    --------------------------------------------------

    CU : entity work.control_unit
        port map (
            instruction => instruction,

            S1    => S1_sig,
            S0    => S0_sig,
            OpCin => OpCin_sig
        );


    --------------------------------------------------
    -- ALU #1 OPERAND A MEMORY
    --------------------------------------------------

    MEM_A1 : entity work.operand_memory

        generic map (
            MEMORY_ID => 0
        )

        port map (
            address => iteration,
            data    => A1_sig
        );


    --------------------------------------------------
    -- ALU #1 OPERAND B MEMORY
    --------------------------------------------------

    MEM_B1 : entity work.operand_memory

        generic map (
            MEMORY_ID => 1
        )

        port map (
            address => iteration,
            data    => B1_sig
        );


    --------------------------------------------------
    -- ALU #2 OPERAND A MEMORY
    --------------------------------------------------

    MEM_A2 : entity work.operand_memory

        generic map (
            MEMORY_ID => 2
        )

        port map (
            address => iteration,
            data    => A2_sig
        );


    --------------------------------------------------
    -- ALU #2 OPERAND B MEMORY
    --------------------------------------------------

    MEM_B2 : entity work.operand_memory

        generic map (
            MEMORY_ID => 3
        )

        port map (
            address => iteration,
            data    => B2_sig
        );


    --------------------------------------------------
    -- ALU #1
    --------------------------------------------------

    ALU1 : entity work.arithmetic_unit_4bit

        port map (
            A        => A1_sig,
            B        => B1_sig,

            S1       => S1_sig,
            S0       => S0_sig,
            OpCin    => OpCin_sig,

            F        => F1,
            CarryOut => Carry1
        );


    --------------------------------------------------
    -- ALU #2
    --------------------------------------------------

    ALU2 : entity work.arithmetic_unit_4bit

        port map (
            A        => A2_sig,
            B        => B2_sig,

            S1       => S1_sig,
            S0       => S0_sig,
            OpCin    => OpCin_sig,

            F        => F2,
            CarryOut => Carry2
        );

end Structural;
