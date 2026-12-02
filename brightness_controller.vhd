
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_button_top is
    port (
        clk   : in  std_logic;
        btn   : in  std_logic_vector(2 downto 0);
        led   : out std_logic
    );
end pwm_button_top;

architecture rtl of pwm_button_top is

    signal reset_pulse    : std_logic;
    signal increase_pulse : std_logic;
    signal decrease_pulse : std_logic;

    signal duty_value : unsigned(7 downto 0);

    signal reset_active : std_logic;

begin

    -- Debounce reset button BTN0
    U_RESET : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => '0',
            button_in    => btn(0),
            button_pulse => reset_pulse
        );

    -- Debounce increase button BTN1
    U_INCREASE : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => reset_pulse,
            button_in    => btn(1),
            button_pulse => increase_pulse
        );

    -- Debounce decrease button BTN2
    U_DECREASE : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => reset_pulse,
            button_in    => btn(2),
            button_pulse => decrease_pulse
        );

    -- Brightness register
    U_BRIGHTNESS : entity work.brightness_controller
        port map (
            clk            => clk,
            reset          => reset_pulse,
            increase_btn   => increase_pulse,
            decrease_btn   => decrease_pulse,
            duty_cycle     => duty_value
        );

    -- PWM generator
    U_PWM : entity work.pwm_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            duty_cycle => duty_value,
            pwm_out    => led
        );

end rtl;
