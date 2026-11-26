library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ripple_carry_adder is

    generic (
        N : integer := 6
    );

    Port (
        A    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        B    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        Cin  : in  STD_LOGIC;
        Sum  : out STD_LOGIC_VECTOR(N-1 downto 0);
        Cout : out STD_LOGIC
    );

end ripple_carry_adder;


architecture Structural of ripple_carry_adder is

    component full_adder
        Port (
            A    : in  STD_LOGIC;
            B    : in  STD_LOGIC;
            Cin  : in  STD_LOGIC;
            Sum  : out STD_LOGIC;
            Cout : out STD_LOGIC
        );
    end component;

    signal Carry : STD_LOGIC_VECTOR(N downto 0);

begin

    Carry(0) <= Cin;

    GEN_ADDER : for i in 0 to N-1 generate

        FA : full_adder
            port map (
                A    => A(i),
                B    => B(i),
                Cin  => Carry(i),
                Sum  => Sum(i),
                Cout => Carry(i+1)
            );

    end generate GEN_ADDER;

    Cout <= Carry(N);

end Structural;
