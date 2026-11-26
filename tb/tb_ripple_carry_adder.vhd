library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ripple_carry_adder is
end tb_ripple_carry_adder;


architecture Behavioral of tb_ripple_carry_adder is

    constant N : integer := 6;

    signal A    : STD_LOGIC_VECTOR(5 downto 0);
    signal B    : STD_LOGIC_VECTOR(5 downto 0);
    signal Cin  : STD_LOGIC;
    signal Sum  : STD_LOGIC_VECTOR(5 downto 0);
    signal Cout : STD_LOGIC;

begin

    UUT : entity work.ripple_carry_adder
        generic map (
            N => N
        )
        port map (
            A    => A,
            B    => B,
            Cin  => Cin,
            Sum  => Sum,
            Cout => Cout
        );


    process
    begin

        -- 0 + 0
        A   <= "000000";
        B   <= "000000";
        Cin <= '0';
        wait for 10 ns;


        -- 1 + 1 = 2
        A   <= "000001";
        B   <= "000001";
        Cin <= '0';
        wait for 10 ns;


        -- 5 + 3 = 8
        A   <= "000101";
        B   <= "000011";
        Cin <= '0';
        wait for 10 ns;


        -- 10 + 20 = 30
        A   <= "001010";
        B   <= "010100";
        Cin <= '0';
        wait for 10 ns;


        -- 31 + 31 = 62
        A   <= "011111";
        B   <= "011111";
        Cin <= '0';
        wait for 10 ns;


        -- 63 + 63 = 126
        A   <= "111111";
        B   <= "111111";
        Cin <= '0';
        wait for 10 ns;


        wait;

    end process;

end Behavioral;
