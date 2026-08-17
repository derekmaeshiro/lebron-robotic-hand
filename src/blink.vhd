library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity blink is
    Port ( clk : in STD_LOGIC;
           led : out STD_LOGIC);
end blink;

architecture Behavioral of blink is
    -- 24-bit counter can count up to ~16.7 million
    signal counter : unsigned(24 downto 0) := (others => '0');
    signal led_state : std_logic := '1'; 
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- 27 MHz clock. Toggling at 13,500,000 gives a 1Hz blink (0.5s on, 0.5s off)
            if counter = 13500000 then
                led_state <= not led_state;
                counter <= (others => '0');
            else
                counter <= counter + 1;
            end if;
        end if;
    end process;

    -- The LEDs on the Tang Nano 9K are active-low (0 = ON, 1 = OFF)
    led <= led_state;
end Behavioral;
