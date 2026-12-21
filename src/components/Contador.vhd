library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity Contador is
    port (
        clock : in  std_logic;
        reset : in  std_logic;
        op    : in  std_logic_vector(1 downto 0);
        a     : in  std_logic_vector(3 downto 0); 
        q     : out std_logic_vector(3 downto 0)
    );
end Contador;

architecture arq of Contador is
begin
    process (clock, reset)
        variable cnt : unsigned(3 downto 0);
    begin
        if reset = '1' then
            cnt := (others => '0');
        elsif rising_edge(clock) then
            case op is
                when "01"   => cnt := unsigned(a);
                when "10"   => cnt := cnt - 1;
                when "11"   => cnt := cnt + 1;
                when others => cnt := cnt;  
            end case;
        end if;
        q <= std_logic_vector(cnt);
    end process;
end arq;
