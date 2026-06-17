-------------------------------------------------------------------------------
-- tb_mux_4to1.vhd - Self-checking testbench for mux_4to1
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use STD.TEXTIO.ALL;

entity tb_mux_4to1 is
end entity tb_mux_4to1;

architecture sim of tb_mux_4to1 is

    constant WIDTH : integer := 8;

    signal sel  : std_logic_vector(1 downto 0) := "00";
    signal in0  : std_logic_vector(WIDTH-1 downto 0) := x"AA";
    signal in1  : std_logic_vector(WIDTH-1 downto 0) := x"BB";
    signal in2  : std_logic_vector(WIDTH-1 downto 0) := x"CC";
    signal in3  : std_logic_vector(WIDTH-1 downto 0) := x"DD";
    signal dout : std_logic_vector(WIDTH-1 downto 0);

    signal pass_count : integer := 0;
    signal fail_count : integer := 0;

    procedure check(
        signal p_count : inout integer;
        signal f_count : inout integer;
        actual   : std_logic_vector;
        expected : std_logic_vector;
        msg      : string
    ) is
    begin
        if actual = expected then
            p_count <= p_count + 1;
            report "PASS: " & msg severity note;
        else
            f_count <= f_count + 1;
            report "FAIL: " & msg severity error;
        end if;
    end procedure;

begin

    DUT: entity work.mux_4to1
        generic map (WIDTH => WIDTH)
        port map (
            sel  => sel,
            in0  => in0,
            in1  => in1,
            in2  => in2,
            in3  => in3,
            dout => dout
        );

    stimulus: process
    begin
        sel <= "00"; wait for 10 ns;
        check(pass_count, fail_count, dout, in0, "sel=00 selects in0 (0xAA)");

        sel <= "01"; wait for 10 ns;
        check(pass_count, fail_count, dout, in1, "sel=01 selects in1 (0xBB)");

        sel <= "10"; wait for 10 ns;
        check(pass_count, fail_count, dout, in2, "sel=10 selects in2 (0xCC)");

        sel <= "11"; wait for 10 ns;
        check(pass_count, fail_count, dout, in3, "sel=11 selects in3 (0xDD)");

        -- Change inputs while sel is held, confirm mux tracks new value
        sel <= "00"; in0 <= x"55"; wait for 10 ns;
        check(pass_count, fail_count, dout, x"55", "in0 updated to 0x55 while selected");

        wait for 10 ns;
        report "=================================================" severity note;
        report "TEST SUMMARY: " & integer'image(pass_count) & " passed, " &
               integer'image(fail_count) & " failed" severity note;
        report "=================================================" severity note;

        assert fail_count = 0
            report "TESTBENCH FAILED: one or more checks did not pass"
            severity failure;

        report "TESTBENCH PASSED: all checks succeeded" severity note;
        wait;
    end process;

end architecture sim;
