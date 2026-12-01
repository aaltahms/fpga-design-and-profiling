library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity simd_top is
    Port (
        clk  : in  STD_LOGIC;

        btnC : in  STD_LOGIC;
        btnU : in  STD_LOGIC;

        sw   : in  STD_LOGIC_VECTOR(2 downto 0);

        seg  : out STD_LOGIC_VECTOR(6 downto 0);
        dp   : out STD_LOGIC;
        an   : out STD_LOGIC_VECTOR(7 downto 0)
    );
end simd_top;

architecture Structural of simd_top is

    --------------------------------------------------
    -- Instruction signal
    --------------------------------------------------

    signal instruction_i :
        STD_LOGIC_VECTOR(2 downto 0);


    --------------------------------------------------
    -- Current iteration
    --------------------------------------------------

    signal iteration_i :
        STD_LOGIC_VECTOR(2 downto 0);


    --------------------------------------------------
    -- ALU outputs
    --------------------------------------------------

    signal F1_i :
        STD_LOGIC_VECTOR(3 downto 0);

    signal F2_i :
        STD_LOGIC_VECTOR(3 downto 0);

begin


    --------------------------------------------------
    -- SWITCH MAPPING
    --
    -- SW2 = S1
    -- SW1 = S0
    -- SW0 = OpCin
    --------------------------------------------------

    instruction_i <= sw;


    --------------------------------------------------
    -- ITERATION CONTROL
    --
    -- BTNC = next iteration
    -- BTNU = reset to iteration 000
    --------------------------------------------------

    ITERATION_CONTROL : entity work.iteration_counter
        port map (
            clk       => clk,
            btn_next  => btnC,
            btn_reset => btnU,
            iteration => iteration_i
        );


    --------------------------------------------------
    -- SIMD CORE
    --------------------------------------------------

    SIMD : entity work.simd_core
        port map (
            instruction => instruction_i,
            iteration   => iteration_i,

            F1 => F1_i,
            F2 => F2_i
        );


    --------------------------------------------------
    -- SEVEN SEGMENT DISPLAY
    --------------------------------------------------

    DISP : entity work.seven_segment_simd
        port map (
            clk       => clk,

            iteration => iteration_i,

            F1 => F1_i,
            F2 => F2_i,

            seg => seg,
            dp  => dp,
            an  => an
        );

end Structural;
