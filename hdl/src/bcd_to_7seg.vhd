-------------------------------------------------------------------------------
-- bcd_to_7seg.vhd
--
-- Combinational BCD (0-9) to 7-segment display decoder.
-- Segment encoding: seg_o = "GFEDCBA" (active-low, common-anode display),
-- matching the standard pin layout used on most FPGA dev boards (e.g. Basys 3).
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bcd_to_7seg is
    port (
        bcd_i : in  std_logic_vector(3 downto 0);   -- 0-9 valid; 10-15 -> blank
        seg_o : out std_logic_vector(6 downto 0)     -- active-low: "GFEDCBA"
    );
end entity bcd_to_7seg;

architecture rtl of bcd_to_7seg is
begin

    process(bcd_i)
    begin
        case bcd_i is
            when "0000" => seg_o <= "1000000";  -- 0
            when "0001" => seg_o <= "1111001";  -- 1
            when "0010" => seg_o <= "0100100";  -- 2
            when "0011" => seg_o <= "0110000";  -- 3
            when "0100" => seg_o <= "0011001";  -- 4
            when "0101" => seg_o <= "0010010";  -- 5
            when "0110" => seg_o <= "0000010";  -- 6
            when "0111" => seg_o <= "1111000";  -- 7
            when "1000" => seg_o <= "0000000";  -- 8
            when "1001" => seg_o <= "0010000";  -- 9
            when others => seg_o <= "1111111";  -- blank (10-15, invalid BCD)
        end case;
    end process;

end architecture rtl;
