library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_unit is
    Port (
        instruction : in  STD_LOGIC_VECTOR(2 downto 0);
        S1          : out STD_LOGIC;
        S0          : out STD_LOGIC;
        OpCin       : out STD_LOGIC
    );
end control_unit;

architecture Behavioral of control_unit is
begin

    S1    <= instruction(2);
    S0    <= instruction(1);
    OpCin <= instruction(0);

end Behavioral;
