-------------------------------------------------------------------------------
-- tb_up_down_counter.vhd - Self-checking testbench for up_down_counter
-- Verifies: reset, up counting, down counting, enable gating, wrap-around,
-- and terminal-count flag.
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_up_down_counter is
end entity tb_up_down_counter;

architecture sim of tb_up_down_counter is

    constant WIDTH : integer := 4;  -- small width: easy to hit wrap-around in sim

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';
    signal enable     : std_logic := '0';
    signal up_down    : std_logic := '1';
    signal count_o    : unsigned(WIDTH-1 downto 0);
    signal term_count : std_logic;

    signal pass_count : integer := 0;
    signal fail_count : integer := 0;

    constant CLK_PERIOD : time := 10 ns;
    signal sim_done : boolean := false;

begin

    DUT: entity work.up_down_counter
        generic map (
            WIDTH       => WIDTH,
            WRAP_AROUND => true
        )
        port map (
            clk        => clk,
            reset      => reset,
            enable     => enable,
            up_down    => up_down,
            count_o    => count_o,
            term_count => term_count
        );

    -- Clock generation
    clk_gen: process
    begin
        while not sim_done loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stimulus: process
        variable v_pass : integer := 0;
        variable v_fail : integer := 0;

        procedure check_val(actual : unsigned; expected : integer; msg : string) is
        begin
            if to_integer(actual) = expected then
                v_pass := v_pass + 1;
                report "PASS: " & msg severity note;
            else
                v_fail := v_fail + 1;
                report "FAIL: " & msg & " (expected " & integer'image(expected) &
                       ", got " & integer'image(to_integer(actual)) & ")" severity error;
            end if;
        end procedure;

        procedure check_bit(actual : std_logic; expected : std_logic; msg : string) is
        begin
            if actual = expected then
                v_pass := v_pass + 1;
                report "PASS: " & msg severity note;
            else
                v_fail := v_fail + 1;
                report "FAIL: " & msg severity error;
            end if;
        end procedure;

    begin
        -- Reset
        reset <= '1'; enable <= '0';
        wait for CLK_PERIOD * 2;
        check_val(count_o, 0, "counter resets to 0");

        -- Hold reset low, enable disabled: count should not change
        reset <= '0'; enable <= '0'; up_down <= '1';
        wait for CLK_PERIOD * 3;
        check_val(count_o, 0, "counter holds at 0 when enable=0");

        -- Count up 5 times
        enable <= '1'; up_down <= '1';
        wait for CLK_PERIOD * 5;
        check_val(count_o, 5, "counter = 5 after 5 up-counts from 0");

        -- Count down 2 times
        up_down <= '0';
        wait for CLK_PERIOD * 2;
        check_val(count_o, 3, "counter = 3 after 2 down-counts from 5");

        -- Drive to max (WIDTH=4 -> max=15) and check terminal count + wraparound
        up_down <= '1';
        wait for CLK_PERIOD * 12;  -- 3 -> 15 is 12 up-counts
        check_val(count_o, 15, "counter reaches max value 15");
        check_bit(term_count, '1', "term_count asserted at max value while counting up");

        wait for CLK_PERIOD * 1;  -- one more up-count should wrap to 0
        check_val(count_o, 0, "counter wraps around to 0 after max");

        -- While still at 0 and about to switch to counting down, term_count
        -- should assert once up_down=0 is applied (combinational on current count)
        up_down <= '0';
        wait for 1 ns;  -- let combinational logic settle before the next clock edge
        check_bit(term_count, '1', "term_count asserted at min value (0) once up_down=0 selected");

        wait for CLK_PERIOD - 1 ns;  -- complete the clock period; counter wraps to 15
        check_val(count_o, 15, "counter wraps to 15 when counting down from 0");

        pass_count <= v_pass;
        fail_count <= v_fail;
        wait for CLK_PERIOD;

        report "=================================================" severity note;
        report "TEST SUMMARY: " & integer'image(v_pass) & " passed, " &
               integer'image(v_fail) & " failed" severity note;
        report "=================================================" severity note;

        assert v_fail = 0
            report "TESTBENCH FAILED: one or more checks did not pass"
            severity failure;

        report "TESTBENCH PASSED: all checks succeeded" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture sim;
