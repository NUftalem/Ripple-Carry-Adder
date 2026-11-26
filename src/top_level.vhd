library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_level is
    Port (
        CLK100MHZ : in  STD_LOGIC;
        SW        : in  STD_LOGIC_VECTOR(11 downto 0);
        LED       : out STD_LOGIC_VECTOR(15 downto 0);
        SEG       : out STD_LOGIC_VECTOR(6 downto 0);
        AN        : out STD_LOGIC_VECTOR(7 downto 0);
        DP        : out STD_LOGIC
    );
end top_level;


architecture Behavioral of top_level is

    signal A       : STD_LOGIC_VECTOR(5 downto 0);
    signal B       : STD_LOGIC_VECTOR(5 downto 0);
    signal Sum     : STD_LOGIC_VECTOR(5 downto 0);
    signal Cout    : STD_LOGIC;

    signal result7 : STD_LOGIC_VECTOR(6 downto 0);

    signal hex_digit : STD_LOGIC_VECTOR(3 downto 0);

    signal counter : unsigned(18 downto 0) := (others => '0');

begin

    ------------------------------------------------
    -- Inputs
    ------------------------------------------------

    A <= SW(5 downto 0);
    B <= SW(11 downto 6);


    ------------------------------------------------
    -- Show inputs on LEDs
    ------------------------------------------------

    LED(5 downto 0)  <= A;
    LED(11 downto 6) <= B;

    LED(12) <= Cout;
    LED(15 downto 13) <= "000";


    ------------------------------------------------
    -- 6-bit Ripple Carry Adder
    ------------------------------------------------

    ADDER : entity work.ripple_carry_adder
        generic map (
            N => 6
        )
        port map (
            A    => A,
            B    => B,
            Cin  => '0',
            Sum  => Sum,
            Cout => Cout
        );


    ------------------------------------------------
    -- Complete 7-bit result
    ------------------------------------------------

    result7 <= Cout & Sum;


    ------------------------------------------------
    -- Display refresh clock
    ------------------------------------------------

    process(CLK100MHZ)
    begin
        if rising_edge(CLK100MHZ) then
            counter <= counter + 1;
        end if;
    end process;


    ------------------------------------------------
    -- Select hexadecimal digit
    --
    -- Right digit = lower 4 bits
    -- Next digit  = upper 3 bits
    ------------------------------------------------

    process(counter, result7)
    begin

        AN <= "11111111";

        if counter(18) = '0' then

            -- Right-most digit
            AN <= "11111110";
            hex_digit <= result7(3 downto 0);

        else

            -- Second digit
            AN <= "11111101";
            hex_digit <= '0' & result7(6 downto 4);

        end if;

    end process;


    ------------------------------------------------
    -- HEX to 7-segment decoder
    ------------------------------------------------

    process(hex_digit)
    begin

        case hex_digit is

            when "0000" => SEG <= "0000001"; -- 0
            when "0001" => SEG <= "1001111"; -- 1
            when "0010" => SEG <= "0010010"; -- 2
            when "0011" => SEG <= "0000110"; -- 3

            when "0100" => SEG <= "1001100"; -- 4
            when "0101" => SEG <= "0100100"; -- 5
            when "0110" => SEG <= "0100000"; -- 6
            when "0111" => SEG <= "0001111"; -- 7

            when "1000" => SEG <= "0000000"; -- 8
            when "1001" => SEG <= "0000100"; -- 9

            when "1010" => SEG <= "0001000"; -- A
            when "1011" => SEG <= "1100000"; -- b
            when "1100" => SEG <= "0110001"; -- C
            when "1101" => SEG <= "1000010"; -- d
            when "1110" => SEG <= "0110000"; -- E
            when "1111" => SEG <= "0111000"; -- F

            when others => SEG <= "1111111";

        end case;

    end process;


    DP <= '1';

end Behavioral;