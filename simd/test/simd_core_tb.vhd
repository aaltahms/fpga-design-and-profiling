library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity simd_core_tb is
end simd_core_tb;

architecture Behavioral of simd_core_tb is

    --------------------------------------------------
    -- Inputs
    --------------------------------------------------

    signal instruction :
        STD_LOGIC_VECTOR(2 downto 0) := "000";

    signal iteration :
        STD_LOGIC_VECTOR(2 downto 0) := "000";


    --------------------------------------------------
    -- Outputs
    --------------------------------------------------

    signal F1 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal F2 :
        STD_LOGIC_VECTOR(3 downto 0);

begin


    --------------------------------------------------
    -- UNIT UNDER TEST
    --------------------------------------------------

    UUT : entity work.simd_core

        port map (
            instruction => instruction,
            iteration   => iteration,

            F1 => F1,
            F2 => F2
        );


    --------------------------------------------------
    -- TEST PROCESS
    --------------------------------------------------

    stimulus : process
    begin

        --------------------------------------------------
        -- USE ITERATION 000 FOR ALL 8 OPERATIONS
        --
        -- ALU #1:
        -- A1 = 3
        -- B1 = 2
        --
        -- ALU #2:
        -- A2 = 6
        -- B2 = 5
        --------------------------------------------------

        iteration <= "000";


        --------------------------------------------------
        -- TEST 1
        -- instruction = 000
        -- A + B
        --
        -- ALU1: 3 + 2 = 5
        -- ALU2: 6 + 5 = 11 = B
        --------------------------------------------------

        instruction <= "000";

        wait for 20 ns;

        assert F1 = "0101"
            report "ERROR: ADD failed for ALU1"
            severity error;

        assert F2 = "1011"
            report "ERROR: ADD failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 2
        -- instruction = 001
        -- A - B
        --
        -- ALU1: 3 - 2 = 1
        -- ALU2: 6 - 5 = 1
        --------------------------------------------------

        instruction <= "001";

        wait for 20 ns;

        assert F1 = "0001"
            report "ERROR: A-B failed for ALU1"
            severity error;

        assert F2 = "0001"
            report "ERROR: A-B failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 3
        -- instruction = 010
        -- NOT(A) + B
        --
        -- ALU1:
        -- NOT(3) = C
        -- C + 2 = E
        --
        -- ALU2:
        -- NOT(6) = 9
        -- 9 + 5 = E
        --------------------------------------------------

        instruction <= "010";

        wait for 20 ns;

        assert F1 = "1110"
            report "ERROR: NOT(A)+B failed for ALU1"
            severity error;

        assert F2 = "1110"
            report "ERROR: NOT(A)+B failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 4
        -- instruction = 011
        -- B - A
        --
        -- ALU1: 2 - 3 = -1 = F
        -- ALU2: 5 - 6 = -1 = F
        --------------------------------------------------

        instruction <= "011";

        wait for 20 ns;

        assert F1 = "1111"
            report "ERROR: B-A failed for ALU1"
            severity error;

        assert F2 = "1111"
            report "ERROR: B-A failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 5
        -- instruction = 100
        -- A - 1
        --
        -- ALU1: 3 - 1 = 2
        -- ALU2: 6 - 1 = 5
        --------------------------------------------------

        instruction <= "100";

        wait for 20 ns;

        assert F1 = "0010"
            report "ERROR: DECREMENT failed for ALU1"
            severity error;

        assert F2 = "0101"
            report "ERROR: DECREMENT failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 6
        -- instruction = 101
        -- A + 1
        --
        -- ALU1: 3 + 1 = 4
        -- ALU2: 6 + 1 = 7
        --------------------------------------------------

        instruction <= "101";

        wait for 20 ns;

        assert F1 = "0100"
            report "ERROR: INCREMENT failed for ALU1"
            severity error;

        assert F2 = "0111"
            report "ERROR: INCREMENT failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 7
        -- instruction = 110
        -- NOT(A)
        --
        -- ALU1: NOT(3) = C
        -- ALU2: NOT(6) = 9
        --------------------------------------------------

        instruction <= "110";

        wait for 20 ns;

        assert F1 = "1100"
            report "ERROR: ONES COMPLEMENT failed for ALU1"
            severity error;

        assert F2 = "1001"
            report "ERROR: ONES COMPLEMENT failed for ALU2"
            severity error;


        --------------------------------------------------
        -- TEST 8
        -- instruction = 111
        -- Two's complement of A
        --
        -- ALU1:
        -- NOT(3) + 1 = D
        --
        -- ALU2:
        -- NOT(6) + 1 = A
        --------------------------------------------------

        instruction <= "111";

        wait for 20 ns;

        assert F1 = "1101"
            report "ERROR: TWOS COMPLEMENT failed for ALU1"
            severity error;

        assert F2 = "1010"
            report "ERROR: TWOS COMPLEMENT failed for ALU2"
            severity error;


        --------------------------------------------------
        -- EXTRA TEST
        -- Prove iteration changes the operand data
        --
        -- Iteration 001:
        -- ALU1: A = 7, B = 3
        -- ALU2: A = 4, B = 1
        --
        -- Operation = ADD
        --
        -- ALU1: 7 + 3 = A
        -- ALU2: 4 + 1 = 5
        --------------------------------------------------

        iteration   <= "001";
        instruction <= "000";

        wait for 20 ns;

        assert F1 = "1010"
            report "ERROR: Iteration 1 ADD failed for ALU1"
            severity error;

        assert F2 = "0101"
            report "ERROR: Iteration 1 ADD failed for ALU2"
            severity error;


        --------------------------------------------------
        -- END OF TESTS
        --------------------------------------------------

        wait;

    end process;

end Behavioral;
