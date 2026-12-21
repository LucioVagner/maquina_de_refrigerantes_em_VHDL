library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity maq_refri_tb is end entity;
architecture sim of maq_refri_tb is
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal mode : std_logic := '0';
    signal cans, stock : std_logic_vector(3 downto 0) := (others => '0');
    signal ticket : std_logic := '1';
    signal value : std_logic_vector(2 downto 0);
    signal release_pulse : std_logic;
    signal h0,h1,h2 : std_logic_vector(6 downto 0);
begin
    clk <= not clk after 5 ns;
    dut: entity work.maq_refri
        generic map (HALF_PERIOD_CYCLES => 1)
        port map(clk,rst,mode,cans,ticket,stock,value,release_pulse,h0,h1,h2);
    process
        procedure tick is
        begin
            wait for 20 ns;
        end procedure;
    begin
        tick;
        assert stock = "0000" and value = "000" and release_pulse = '0' severity failure;
        rst <= '0';
        ticket <= '0';
        for i in 1 to 5 loop tick; end loop;
        assert value = "101" and stock = "0000" and release_pulse = '0' severity failure;
        tick;
        assert value = "101" and release_pulse = '0' severity failure;
        mode <= '1'; cans <= "1110"; tick;
        assert stock = "1110" and value = "101" and release_pulse = '0' severity failure;
        cans <= "0100"; tick;
        assert stock = "1111" and h1 = "1111001" and h0 = "0010010" severity failure;
        mode <= '0'; ticket <= '1'; tick;
        assert stock = "1110" and value = "000" and release_pulse = '1' severity failure;
        tick;
        assert stock = "1110" and release_pulse = '0' severity failure;
        ticket <= '0';
        for i in 1 to 5 loop tick; end loop;
        assert value = "101" and h2 = "0010010" severity failure;
        ticket <= '1'; tick;
        assert stock = "1101" and value = "000" and release_pulse = '1' severity failure;
        rst <= '1'; tick;
        assert stock = "0000" and value = "000" and release_pulse = '0' severity failure;
        report "Testes de reset, fichas, venda, estoque e displays concluídos";
        finish;
    end process;
end architecture;
