library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arithmetic_unit_4bit is
    Port (
        A        : in  STD_LOGIC_VECTOR(3 downto 0);
        B        : in  STD_LOGIC_VECTOR(3 downto 0);

        S1       : in  STD_LOGIC;
        S0       : in  STD_LOGIC;
        OpCin    : in  STD_LOGIC;

        F        : out STD_LOGIC_VECTOR(3 downto 0);
        CarryOut : out STD_LOGIC
    );
end arithmetic_unit_4bit;


architecture Structural of arithmetic_unit_4bit is

    --------------------------------------------------------------------
    -- Internal carry signals
    --------------------------------------------------------------------
    signal C1 : STD_LOGIC;
    signal C2 : STD_LOGIC;
    signal C3 : STD_LOGIC;

begin

    --------------------------------------------------------------------
    -- Bit 0 - Least Significant Bit
    --
    -- The initial CarryIn is the operation Cin from the selection table.
    --------------------------------------------------------------------
    AU0 : entity work.arithmetic_unit_1bit
        port map (
            A        => A(0),
            B        => B(0),

            S1       => S1,
            S0       => S0,

            OpCin    => OpCin,
            CarryIn  => OpCin,

            F        => F(0),
            CarryOut => C1
        );


    --------------------------------------------------------------------
    -- Bit 1
    --------------------------------------------------------------------
    AU1 : entity work.arithmetic_unit_1bit
        port map (
            A        => A(1),
            B        => B(1),

            S1       => S1,
            S0       => S0,

            OpCin    => OpCin,
            CarryIn  => C1,

            F        => F(1),
            CarryOut => C2
        );


    --------------------------------------------------------------------
    -- Bit 2
    --------------------------------------------------------------------
    AU2 : entity work.arithmetic_unit_1bit
        port map (
            A        => A(2),
            B        => B(2),

            S1       => S1,
            S0       => S0,

            OpCin    => OpCin,
            CarryIn  => C2,

            F        => F(2),
            CarryOut => C3
        );


    --------------------------------------------------------------------
    -- Bit 3 - Most Significant Bit
    --------------------------------------------------------------------
    AU3 : entity work.arithmetic_unit_1bit
        port map (
            A        => A(3),
            B        => B(3),

            S1       => S1,
            S0       => S0,

            OpCin    => OpCin,
            CarryIn  => C3,

            F        => F(3),
            CarryOut => CarryOut
        );

end Structural;
