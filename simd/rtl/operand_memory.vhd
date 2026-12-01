library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity operand_memory is

    generic (
        MEMORY_ID : integer := 0
    );

    Port (
        address : in  STD_LOGIC_VECTOR(2 downto 0);
        data    : out STD_LOGIC_VECTOR(3 downto 0)
    );

end operand_memory;


architecture Behavioral of operand_memory is

begin

    process(address)
    begin

        --------------------------------------------------
        -- MEMORY 0
        -- ALU #1 OPERAND A
        --------------------------------------------------

        if MEMORY_ID = 0 then

            case address is

                when "000" => data <= "0011"; -- 3
                when "001" => data <= "0111"; -- 7
                when "010" => data <= "0101"; -- 5
                when "011" => data <= "0001"; -- 1

                when "100" => data <= "0100"; -- 4
                when "101" => data <= "0110"; -- 6
                when "110" => data <= "0010"; -- 2
                when "111" => data <= "0111"; -- 7

                when others => data <= "0000";

            end case;


        --------------------------------------------------
        -- MEMORY 1
        -- ALU #1 OPERAND B
        --------------------------------------------------

        elsif MEMORY_ID = 1 then

            case address is

                when "000" => data <= "0010"; -- 2
                when "001" => data <= "0011"; -- 3
                when "010" => data <= "0001"; -- 1
                when "011" => data <= "0110"; -- 6

                when "100" => data <= "0100"; -- 4
                when "101" => data <= "0010"; -- 2
                when "110" => data <= "0001"; -- 1
                when "111" => data <= "0101"; -- 5

                when others => data <= "0000";

            end case;


        --------------------------------------------------
        -- MEMORY 2
        -- ALU #2 OPERAND A
        --------------------------------------------------

        elsif MEMORY_ID = 2 then

            case address is

                when "000" => data <= "0110"; -- 6
                when "001" => data <= "0100"; -- 4
                when "010" => data <= "0010"; -- 2
                when "011" => data <= "0111"; -- 7

                when "100" => data <= "0011"; -- 3
                when "101" => data <= "0101"; -- 5
                when "110" => data <= "0100"; -- 4
                when "111" => data <= "0001"; -- 1

                when others => data <= "0000";

            end case;


        --------------------------------------------------
        -- MEMORY 3
        -- ALU #2 OPERAND B
        --------------------------------------------------

        elsif MEMORY_ID = 3 then

            case address is

                when "000" => data <= "0101"; -- 5
                when "001" => data <= "0001"; -- 1
                when "010" => data <= "0111"; -- 7
                when "011" => data <= "0010"; -- 2

                when "100" => data <= "0001"; -- 1
                when "101" => data <= "0011"; -- 3
                when "110" => data <= "0111"; -- 7
                when "111" => data <= "0011"; -- 3

                when others => data <= "0000";

            end case;


        --------------------------------------------------
        -- INVALID MEMORY ID
        --------------------------------------------------

        else

            data <= "0000";

        end if;

    end process;

end Behavioral;
