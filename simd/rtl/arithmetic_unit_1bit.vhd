library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arithmetic_unit_1bit is
    Port (
        A        : in  STD_LOGIC;
        B        : in  STD_LOGIC;

        S1       : in  STD_LOGIC;
        S0       : in  STD_LOGIC;

        OpCin    : in  STD_LOGIC;
        CarryIn  : in  STD_LOGIC;

        F        : out STD_LOGIC;
        CarryOut : out STD_LOGIC
    );
end arithmetic_unit_1bit;


architecture Behavioral of arithmetic_unit_1bit is

    signal X   : STD_LOGIC;
    signal Y   : STD_LOGIC;
    signal Sel : STD_LOGIC_VECTOR(1 downto 0);

begin

    --------------------------------------------------------------------
    -- Combine S1 and S0 into one 2-bit selection signal
    --------------------------------------------------------------------
    Sel(1) <= S1;
    Sel(0) <= S0;


    --------------------------------------------------------------------
    -- Select X
    --
    -- S0 = 0 : X = A
    -- S0 = 1 : X = NOT A
    --------------------------------------------------------------------
    X <= A xor S0;


    --------------------------------------------------------------------
    -- Select Y according to the operation
    --------------------------------------------------------------------
    process(Sel, OpCin, B)
    begin

        case Sel is

            ------------------------------------------------------------
            -- S1 S0 = 00
            --
            -- OpCin = 0 : Y = B
            -- OpCin = 1 : Y = NOT B
            ------------------------------------------------------------
            when "00" =>
                Y <= B xor OpCin;


            ------------------------------------------------------------
            -- S1 S0 = 01
            --
            -- Y = B
            ------------------------------------------------------------
            when "01" =>
                Y <= B;


            ------------------------------------------------------------
            -- S1 S0 = 10
            --
            -- OpCin = 0 : Y = 1
            -- OpCin = 1 : Y = 0
            ------------------------------------------------------------
            when "10" =>
                Y <= not OpCin;


            ------------------------------------------------------------
            -- S1 S0 = 11
            --
            -- Y = 0
            ------------------------------------------------------------
            when "11" =>
                Y <= '0';


            when others =>
                Y <= '0';

        end case;

    end process;


    --------------------------------------------------------------------
    -- 1-bit Full Adder
    --------------------------------------------------------------------
    F <= X xor Y xor CarryIn;

    CarryOut <= (X and Y) or
                (X and CarryIn) or
                (Y and CarryIn);

end Behavioral;
