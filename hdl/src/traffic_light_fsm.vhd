-------------------------------------------------------------------------------
-- traffic_light_fsm.vhd
--
-- Moore FSM: 3-state traffic light controller with pedestrian crossing request.
--
-- States:  S_RED -> S_GREEN -> S_YELLOW -> S_RED ...
-- A pedestrian request (ped_req) extends the RED state by holding traffic
-- stopped until ped_req is deasserted, then resumes the normal cycle.
--
-- Synthesizable: synchronous process with single clock, synchronous reset.
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity traffic_light_fsm is
    generic (
        RED_TICKS    : integer := 5;   -- clock ticks to stay RED (minimum)
        GREEN_TICKS  : integer := 8;   -- clock ticks to stay GREEN
        YELLOW_TICKS : integer := 3    -- clock ticks to stay YELLOW
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;                      -- synchronous, active-high
        ped_req  : in  std_logic;                       -- pedestrian crossing request
        tick_en  : in  std_logic;                       -- 1 Hz enable pulse (from a prescaler)
        red_o    : out std_logic;
        yellow_o : out std_logic;
        green_o  : out std_logic;
        walk_o   : out std_logic                        -- pedestrian "walk" indicator
    );
end entity traffic_light_fsm;

architecture rtl of traffic_light_fsm is

    type state_t is (S_RED, S_GREEN, S_YELLOW, S_WALK);
    signal state, next_state : state_t;

    signal counter      : unsigned(7 downto 0) := (others => '0');
    signal counter_done : std_logic;

    -- Per-state tick limit, selected combinationally for the counter compare
    signal tick_limit : unsigned(7 downto 0);

begin

    ---------------------------------------------------------------------
    -- Tick limit selection (combinational)
    ---------------------------------------------------------------------
    tick_limit <= to_unsigned(RED_TICKS, 8)    when state = S_RED    else
                  to_unsigned(GREEN_TICKS, 8)  when state = S_GREEN  else
                  to_unsigned(YELLOW_TICKS, 8) when state = S_YELLOW else
                  to_unsigned(RED_TICKS, 8);   -- S_WALK uses RED_TICKS as hold time

    counter_done <= '1' when counter >= tick_limit else '0';

    ---------------------------------------------------------------------
    -- Counter process: counts ticks within the current state
    ---------------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                counter <= (others => '0');
            elsif tick_en = '1' then
                if state /= next_state then
                    counter <= (others => '0');   -- reset on state change
                else
                    counter <= counter + 1;
                end if;
            end if;
        end if;
    end process;

    ---------------------------------------------------------------------
    -- State register
    ---------------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= S_RED;
            else
                state <= next_state;
            end if;
        end if;
    end process;

    ---------------------------------------------------------------------
    -- Next-state logic (combinational)
    ---------------------------------------------------------------------
    process(state, counter_done, ped_req, tick_en)
    begin
        next_state <= state;  -- default: hold

        if tick_en = '1' and counter_done = '1' then
            case state is
                when S_RED =>
                    if ped_req = '1' then
                        next_state <= S_WALK;
                    else
                        next_state <= S_GREEN;
                    end if;

                when S_GREEN =>
                    next_state <= S_YELLOW;

                when S_YELLOW =>
                    next_state <= S_RED;

                when S_WALK =>
                    if ped_req = '0' then
                        next_state <= S_GREEN;
                    else
                        next_state <= S_WALK;  -- hold walk while requested
                    end if;
            end case;
        end if;
    end process;

    ---------------------------------------------------------------------
    -- Moore outputs: depend only on current state
    ---------------------------------------------------------------------
    red_o    <= '1' when (state = S_RED or state = S_WALK) else '0';
    green_o  <= '1' when state = S_GREEN  else '0';
    yellow_o <= '1' when state = S_YELLOW else '0';
    walk_o   <= '1' when state = S_WALK   else '0';

end architecture rtl;
