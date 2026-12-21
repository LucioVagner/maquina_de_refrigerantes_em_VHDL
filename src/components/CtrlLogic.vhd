library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity CtrlLogic is
    port (
        I_Mode      : in  std_logic;
        I_CanNumber : in  std_logic_vector(3 downto 0);
        I_ticket    : in  std_logic;
        I_release   : in  std_logic;  -- solicitação de venda aceita no próximo clock
        fichas      : in  std_logic_vector(2 downto 0);
        estoque     : in  std_logic_vector(3 downto 0);
        op_fichas   : out std_logic_vector(1 downto 0);
        op_estoque  : out std_logic_vector(1 downto 0);
        load_val    : out std_logic_vector(3 downto 0);
        venda_ok    : out std_logic
    );
end CtrlLogic;

architecture arq of CtrlLogic is
begin
    venda_ok <= '1' when I_Mode = '0' and fichas = "101" and estoque /= "0000" else '0';

    process(I_Mode, I_ticket, fichas, I_release, estoque, I_CanNumber)
        variable soma : unsigned(4 downto 0);
    begin
        op_fichas <= "00";
        op_estoque <= "00";
        load_val <= (others => '0');
        if I_Mode = '1' then
            soma := resize(unsigned(estoque), 5) + resize(unsigned(I_CanNumber), 5);
            op_estoque <= "01";
            if soma > 15 then
                load_val <= "1111";
            else
                load_val <= std_logic_vector(soma(3 downto 0));
            end if;
        elsif I_release = '1' and estoque /= "0000" and fichas = "101" then
            op_fichas <= "01";
            op_estoque <= "10";
        elsif I_ticket = '0' and unsigned(fichas) < 5 then
            op_fichas <= "11";
        end if;
    end process;
end architecture;
