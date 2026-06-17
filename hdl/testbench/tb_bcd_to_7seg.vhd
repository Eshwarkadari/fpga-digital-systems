-------------------------------------------------------------------------------
-- tb_bcd_to_7seg.vhd - Self-checking testbench for bcd_to_7seg
-- Exhaustively checks all 16 input combinations (0-9 valid digits, 10-15 blank).
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_bcd_to_7seg is
end entity tb_bcd_to_7seg;

architecture sim of tb_bcd_to_7seg is

    signal bcd_i : std_logic_vector(3 downto 0) := "0000";
    signal seg_o : std_logic_vector(6 downto 0);

    signal pass_count : integer := 0;
    signal fail_count : integer := 0;

    type seg_table_t is array (0 to 15) of std_logic_vector(6 downto 0);
    constant EXPECTED : seg_table_t := (
        "1000000",  -- 0
        "1111001",  -- 1
        "0100100",  -- 2
        "0110000",  -- 3
        "0011001",  -- 4
        "0010010",  -- 5
        "0000010",  -- 6
        "1111000",  -- 7
        "0000000",  -- 8
        "0010000",  -- 9
        "1111111",  -- 10 (blank)
        "1111111",  -- 11 (blank)
        "1111111",  -- 12 (blank)
        "1111111",  -- 13 (blank)
        "1111111",  -- 14 (blank)
        "1111111"   -- 15 (blank)
    );

begin

    DUT: entity work.bcd_to_7seg
        port map (
            bcd_i => bcd_i,
            seg_o => seg_o
        );

    stimulus: process
        variable v_pass : integer := 0;
        variable v_fail : integer := 0;
    begin
        for i in 0 to 15 loop
            bcd_i <= std_logic_vector(to_unsigned(i, 4));
            wait for 10 ns;

            if seg_o = EXPECTED(i) then
                v_pass := v_pass + 1;
                report "PASS: BCD " & integer'image(i) & " -> correct segment pattern" severity note;
            else
                v_fail := v_fail + 1;
                report "FAIL: BCD " & integer'image(i) & " -> unexpected segment pattern" severity error;
            end if;
        end loop;

        pass_count <= v_pass;
        fail_count <= v_fail;
        wait for 10 ns;

        report "=================================================" severity note;
        report "TEST SUMMARY: " & integer'image(v_pass) & " passed, " &
               integer'image(v_fail) & " failed" severity note;
        report "=================================================" severity note;

        assert v_fail = 0
            report "TESTBENCH FAILED: one or more checks did not pass"
            severity failure;

        report "TESTBENCH PASSED: all checks succeeded" severity note;
        wait;
    end process;

end architecture sim;
