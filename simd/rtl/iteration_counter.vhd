library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity iteration_counter is
    Port (
        clk       : in  STD_LOGIC;
        btn_next  : in  STD_LOGIC;
        btn_reset : in  STD_LOGIC;
        iteration : out STD_LOGIC_VECTOR(2 downto 0)
    );
end iteration_counter;

architecture Behavioral of iteration_counter is

    signal btn_next_meta  : STD_LOGIC := '0';
    signal btn_next_sync  : STD_LOGIC := '0';

    signal btn_reset_meta : STD_LOGIC := '0';
    signal btn_reset_sync : STD_LOGIC := '0';

    signal next_stable  : STD_LOGIC := '0';
    signal next_last    : STD_LOGIC := '0';

    signal reset_stable : STD_LOGIC := '0';

    constant DEBOUNCE_MAX : integer := 1000000;

    signal next_count :
        integer range 0 to DEBOUNCE_MAX - 1 := 0;

    signal reset_count :
        integer range 0 to DEBOUNCE_MAX - 1 := 0;

    signal iteration_reg :
        unsigned(2 downto 0) := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then

            --------------------------------------------------
            -- Synchronize NEXT button
            --------------------------------------------------

            btn_next_meta <= btn_next;
            btn_next_sync <= btn_next_meta;


            --------------------------------------------------
            -- Synchronize RESET button
            --------------------------------------------------

            btn_reset_meta <= btn_reset;
            btn_reset_sync <= btn_reset_meta;


            --------------------------------------------------
            -- Debounce NEXT button
            --------------------------------------------------

            if btn_next_sync = next_stable then

                next_count <= 0;

            elsif next_count = DEBOUNCE_MAX - 1 then

                next_stable <= btn_next_sync;
                next_count <= 0;

            else

                next_count <= next_count + 1;

            end if;


            --------------------------------------------------
            -- Debounce RESET button
            --------------------------------------------------

            if btn_reset_sync = reset_stable then

                reset_count <= 0;

            elsif reset_count = DEBOUNCE_MAX - 1 then

                reset_stable <= btn_reset_sync;
                reset_count <= 0;

            else

                reset_count <= reset_count + 1;

            end if;


            --------------------------------------------------
            -- Reset has priority
            --------------------------------------------------

            if reset_stable = '1' then

                iteration_reg <= (others => '0');

            elsif (next_stable = '1') and
                  (next_last = '0') then

                iteration_reg <= iteration_reg + 1;

            end if;


            --------------------------------------------------
            -- Save previous NEXT state
            --------------------------------------------------

            next_last <= next_stable;

        end if;
    end process;


    iteration <= STD_LOGIC_VECTOR(iteration_reg);

end Behavioral;
