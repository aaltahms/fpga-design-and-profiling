library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_exhaustive_tb is
end entity;

architecture test of alu_exhaustive_tb is
    signal a, b, result_bits : std_logic_vector(3 downto 0);
    signal opcode : std_logic_vector(2 downto 0);
    signal carry : std_logic;
begin
    unit_under_test : entity work.arithmetic_unit_4bit
        port map (A => a, B => b, S1 => opcode(2), S0 => opcode(1),
                  OpCin => opcode(0), F => result_bits, CarryOut => carry);

    process
        variable wide_sum : natural;
        variable actual : std_logic_vector(4 downto 0);
    begin
        for op in 0 to 7 loop
            for left in 0 to 15 loop
                for right in 0 to 15 loop
                    a <= std_logic_vector(to_unsigned(left, 4));
                    b <= std_logic_vector(to_unsigned(right, 4));
                    opcode <= std_logic_vector(to_unsigned(op, 3));
                    -- Keep the fifth bit so the arithmetic oracle also checks carry.
                    case op is
                        when 0 => wide_sum := left + right;
                        when 1 => wide_sum := left + 16 - right;
                        when 2 => wide_sum := 15 - left + right;
                        when 3 => wide_sum := 16 - left + right;
                        when 4 => wide_sum := left + 15;
                        when 5 => wide_sum := left + 1;
                        when 6 => wide_sum := 15 - left;
                        when others => wide_sum := 16 - left;
                    end case;
                    wait for 1 ns;
                    actual := carry & result_bits;
                    assert actual = std_logic_vector(to_unsigned(wide_sum, 5))
                        report "ALU mismatch, opcode " & integer'image(op)
                           & ", A " & integer'image(left) & ", B " & integer'image(right)
                        severity failure;
                end loop;
            end loop;
        end loop;
        report "All 2048 ALU result and carry combinations passed.";
        wait;
    end process;
end architecture;
