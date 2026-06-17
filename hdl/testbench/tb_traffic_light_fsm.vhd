-------------------------------------------------------------------------------
-- tb_traffic_light_fsm.vhd - Self-checking testbench for traffic_light_fsm
-- Uses small tick counts (generics) to keep simulation time short while still
-- exercising the full RED -> GREEN -> YELLOW -> RED cycle and the pedestrian
-- WALK path.
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_traffic_light_fsm is
end entity tb_traffic_light_fsm;

architecture sim of tb_traffic_light_fsm is

    constant RED_TICKS    : integer := 3;
    constant GREEN_TICKS  : integer := 4;
    constant YELLOW_TICKS : integer := 2;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal ped_req  : std_logic := '0';
    signal tick_en  : std_logic := '0';
    signal red_o    : std_logic;
    signal yellow_o : std_logic;
    signal green_o  : std_logic;
    signal walk_o   : std_logic;

    constant CLK_PERIOD : time := 10 ns;
    signal sim_done : boolean := false;

    signal pass_count : integer := 0;
    signal fail_count : integer := 0;

begin

    DUT: entity work.traffic_light_fsm
        generic map (
            RED_TICKS    => RED_TICKS,
            GREEN_TICKS  => GREEN_TICKS,
            YELLOW_TICKS => YELLOW_TICKS
        )
        port map (
            clk      => clk,
            reset    => reset,
            ped_req  => ped_req,
            tick_en  => tick_en,
            red_o    => red_o,
            yellow_o => yellow_o,
            green_o  => green_o,
            walk_o   => walk_o
        );

    clk_gen: process
    begin
        while not sim_done loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- tick_en pulses once per clock for this testbench (1:1 — simplest case)
    tick_en <= '1';

    stimulus: process
        variable v_pass : integer := 0;
        variable v_fail : integer := 0;

        procedure check_state(
            r, y, g, w : std_logic;
            er, ey, eg, ew : std_logic;
            msg : string
        ) is
        begin
            if r = er and y = ey and g = eg and w = ew then
                v_pass := v_pass + 1;
                report "PASS: " & msg severity note;
            else
                v_fail := v_fail + 1;
                report "FAIL: " & msg &
                       " (red=" & std_logic'image(r) & " yellow=" & std_logic'image(y) &
                       " green=" & std_logic'image(g) & " walk=" & std_logic'image(w) & ")"
                       severity error;
            end if;
        end procedure;

    begin
        -- Reset: should be in RED state. Release reset after 2 cycles (t=20ns).
        reset <= '1';
        wait for CLK_PERIOD * 2;
        check_state(red_o, yellow_o, green_o, walk_o, '1','0','0','0', "after reset, state = RED");
        reset <= '0';

        -- RED holds for cycles at t=30,40,50ns (RED_TICKS=3), GREEN begins at t=60ns
        wait for CLK_PERIOD * 4;  -- now at t=60ns
        check_state(red_o, yellow_o, green_o, walk_o, '0','0','1','0', "RED_TICKS elapsed, state = GREEN (no ped request)");

        -- GREEN holds t=60..100ns, YELLOW begins at t=110ns
        wait for CLK_PERIOD * 5;  -- now at t=110ns
        check_state(red_o, yellow_o, green_o, walk_o, '0','1','0','0', "GREEN_TICKS elapsed, state = YELLOW");

        -- YELLOW holds t=110..130ns, RED begins at t=140ns
        wait for CLK_PERIOD * 3;  -- now at t=140ns
        check_state(red_o, yellow_o, green_o, walk_o, '1','0','0','0', "YELLOW_TICKS elapsed, state = RED (cycle complete)");

        -- Assert ped_req partway through this RED hold (t=160ns); WALK begins at t=180ns
        wait for CLK_PERIOD * 2;  -- now at t=160ns
        ped_req <= '1';
        wait for CLK_PERIOD * 2;  -- now at t=180ns
        check_state(red_o, yellow_o, green_o, walk_o, '1','0','0','1', "with ped_req held, state = WALK (red still shown)");

        -- WALK holds while ped_req remains asserted
        wait for CLK_PERIOD * 5;  -- now at t=230ns, still well within the WALK hold
        check_state(red_o, yellow_o, green_o, walk_o, '1','0','0','1', "WALK state holds while ped_req still asserted");

        -- Release ped_req at t=260ns (still in WALK); GREEN begins at t=270ns
        wait for CLK_PERIOD * 3;  -- now at t=260ns
        ped_req <= '0';
        wait for CLK_PERIOD;      -- now at t=270ns
        check_state(red_o, yellow_o, green_o, walk_o, '0','0','1','0', "after ped_req released, state = GREEN");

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
