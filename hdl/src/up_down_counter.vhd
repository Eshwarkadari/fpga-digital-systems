-------------------------------------------------------------------------------
-- up_down_counter.vhd
--
-- Parameterizable synchronous up/down counter with enable, synchronous reset,
-- and terminal-count flag. Wraps around at min/max when WRAP_AROUND = true,
-- otherwise saturates.
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity up_down_counter is
    generic (
        WIDTH       : integer := 8;
        WRAP_AROUND : boolean := true
    );
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;                          -- synchronous, active-high
        enable     : in  std_logic;
        up_down    : in  std_logic;                           -- '1' = count up, '0' = count down
        count_o    : out unsigned(WIDTH-1 downto 0);
        term_count : out std_logic                            -- '1' when at max (counting up) or min (counting down)
    );
end entity up_down_counter;

architecture rtl of up_down_counter is
    signal count_reg : unsigned(WIDTH-1 downto 0);
    constant MAX_VAL : unsigned(WIDTH-1 downto 0) := (others => '1');
    constant MIN_VAL : unsigned(WIDTH-1 downto 0) := (others => '0');
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                count_reg <= (others => '0');
            elsif enable = '1' then
                if up_down = '1' then
                    -- Counting up
                    if count_reg = MAX_VAL then
                        if WRAP_AROUND then
                            count_reg <= MIN_VAL;
                        end if;
                        -- else: saturate (hold)
                    else
                        count_reg <= count_reg + 1;
                    end if;
                else
                    -- Counting down
                    if count_reg = MIN_VAL then
                        if WRAP_AROUND then
                            count_reg <= MAX_VAL;
                        end if;
                        -- else: saturate (hold)
                    else
                        count_reg <= count_reg - 1;
                    end if;
                end if;
            end if;
        end if;
    end process;

    count_o    <= count_reg;
    term_count <= '1' when (up_down = '1' and count_reg = MAX_VAL) or
                           (up_down = '0' and count_reg = MIN_VAL)
                  else '0';

end architecture rtl;
