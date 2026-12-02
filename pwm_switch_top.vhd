
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_switch_top is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        sw    : in  std_logic_vector(3 downto 0);
        led   : out std_logic
    );
end pwm_switch_top;

architecture rtl of pwm_switch_top is

    signal duty_value : unsigned(7 downto 0);

begin

    -- Expand the 4-bit switch value into 8 bits
    duty_value <= unsigned(sw & sw);

    -- PWM generator
    U_PWM : entity work.pwm_controller
        port map (
            clk        => clk,
            reset      => reset,
            duty_cycle => duty_value,
            pwm_out    => led
        );

end rtl;
