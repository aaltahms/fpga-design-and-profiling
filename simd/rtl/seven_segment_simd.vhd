library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity seven_segment_simd is
    Port (
        clk       : in  STD_LOGIC;
        iteration : in  STD_LOGIC_VECTOR(2 downto 0);

        F1        : in  STD_LOGIC_VECTOR(3 downto 0);
        F2        : in  STD_LOGIC_VECTOR(3 downto 0);

        seg       : out STD_LOGIC_VECTOR(6 downto 0);
        dp        : out STD_LOGIC;
        an        : out STD_LOGIC_VECTOR(7 downto 0)
    );
end seven_segment_simd;

architecture Behavioral of seven_segment_simd is

    signal refresh_counter :
        unsigned(19 downto 0) := (others => '0');

    signal display_select :
        STD_LOGIC_VECTOR(1 downto 0);

    signal digit_value :
        STD_LOGIC_VECTOR(3 downto 0);

begin

    --------------------------------------------------
    -- Decimal point OFF
    -- Active-low output
    --------------------------------------------------

    dp <= '1';


    --------------------------------------------------
    -- Display refresh counter
    --------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then
            refresh_counter <= refresh_counter + 1;
        end if;
    end process;


    --------------------------------------------------
    -- Select refresh phase
    --------------------------------------------------

    display_select <=
        STD_LOGIC_VECTOR(refresh_counter(19 downto 18));


    --------------------------------------------------
    -- Digit multiplexer
    --
    -- Rightmost digit = F1
    -- Next digit      = F2
    -- Third digit     = iteration
    -- Remaining digits OFF
    --------------------------------------------------

    process(display_select, iteration, F1, F2)
    begin

        -- Default state
        an <= "11111111";
        digit_value <= "0000";

        case display_select is

            --------------------------------------------------
            -- AN0
            -- Rightmost digit = ALU #1 result
            --------------------------------------------------

            when "00" =>

                an <= "11111110";
                digit_value <= F1;


            --------------------------------------------------
            -- AN1
            -- Second digit = ALU #2 result
            --------------------------------------------------

            when "01" =>

                an <= "11111101";
                digit_value <= F2;


            --------------------------------------------------
            -- AN2
            -- Third digit = iteration number
            --------------------------------------------------

            when "10" =>

                an <= "11111011";
                digit_value <= '0' & iteration;


            --------------------------------------------------
            -- All digits OFF
            --------------------------------------------------

            when others =>

                an <= "11111111";
                digit_value <= "0000";

        end case;

    end process;


    --------------------------------------------------
    -- HEX TO 7-SEGMENT DECODER
    --
    -- seg(6 downto 0) = G F E D C B A
    -- Active LOW
    --------------------------------------------------

    process(digit_value)
    begin

        case digit_value is

            when "0000" => seg <= "1000000"; -- 0
            when "0001" => seg <= "1111001"; -- 1
            when "0010" => seg <= "0100100"; -- 2
            when "0011" => seg <= "0110000"; -- 3

            when "0100" => seg <= "0011001"; -- 4
            when "0101" => seg <= "0010010"; -- 5
            when "0110" => seg <= "0000010"; -- 6
            when "0111" => seg <= "1111000"; -- 7

            when "1000" => seg <= "0000000"; -- 8
            when "1001" => seg <= "0010000"; -- 9
            when "1010" => seg <= "0001000"; -- A
            when "1011" => seg <= "0000011"; -- B

            when "1100" => seg <= "1000110"; -- C
            when "1101" => seg <= "0100001"; -- D
            when "1110" => seg <= "0000110"; -- E

            when others => seg <= "0001110"; -- F

        end case;

    end process;

end Behavioral;
