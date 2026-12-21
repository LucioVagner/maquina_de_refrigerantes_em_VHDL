library ieee;
use ieee.std_logic_1164.all;

entity Div_freq1Hz is
    generic (HALF_PERIOD_CYCLES : positive := 13500000);
    port (clock, reset : in std_logic; q : out std_logic);
end entity;

architecture arq of Div_freq1Hz is
    signal count : natural range 0 to HALF_PERIOD_CYCLES - 1;
    signal level : std_logic;
begin
    process(clock, reset)
    begin
        if reset = '1' then
            count <= 0;
            level <= '0';
        elsif rising_edge(clock) then
            if count = HALF_PERIOD_CYCLES - 1 then
                count <= 0;
                level <= not level;
            else
                count <= count + 1;
            end if;
        end if;
    end process;
    q <= level;
end architecture;
