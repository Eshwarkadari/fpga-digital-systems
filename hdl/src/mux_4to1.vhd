-------------------------------------------------------------------------------
-- mux_4to1.vhd
--
-- Generic-width 4-to-1 multiplexer, behavioral description.
-- Synthesizes to a LUT-based mux (or dedicated mux primitives on Xilinx FPGAs).
-------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux_4to1 is
    generic (
        WIDTH : integer := 8
    );
    port (
        sel  : in  std_logic_vector(1 downto 0);
        in0  : in  std_logic_vector(WIDTH-1 downto 0);
        in1  : in  std_logic_vector(WIDTH-1 downto 0);
        in2  : in  std_logic_vector(WIDTH-1 downto 0);
        in3  : in  std_logic_vector(WIDTH-1 downto 0);
        dout : out std_logic_vector(WIDTH-1 downto 0)
    );
end entity mux_4to1;

architecture rtl of mux_4to1 is
begin

    process(sel, in0, in1, in2, in3)
    begin
        case sel is
            when "00"   => dout <= in0;
            when "01"   => dout <= in1;
            when "10"   => dout <= in2;
            when "11"   => dout <= in3;
            when others => dout <= (others => '0');  -- covers 'U'/'X' in simulation
        end case;
    end process;

end architecture rtl;
