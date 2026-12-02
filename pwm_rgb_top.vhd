
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_rgb_top is
    port (
        clk : in std_logic;

        sw  : in std_logic_vector(1 downto 0);
        btn : in std_logic_vector(2 downto 0);

        led5_r : out std_logic;
        led5_g : out std_logic;
        led5_b : out std_logic
    );
end pwm_rgb_top;

architecture rtl of pwm_rgb_top is

    signal reset_pulse    : std_logic;
    signal increase_pulse : std_logic;
    signal decrease_pulse : std_logic;

    signal inc_r, inc_g, inc_b : std_logic;
    signal dec_r, dec_g, dec_b : std_logic;

    signal duty_r : unsigned(7 downto 0);
    signal duty_g : unsigned(7 downto 0);
    signal duty_b : unsigned(7 downto 0);

begin

    -- BTN0: Reset
    U_RESET : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => '0',
            button_in    => btn(0),
            button_pulse => reset_pulse
        );

    -- BTN1: Increase brightness
    U_INCREASE : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => reset_pulse,
            button_in    => btn(1),
            button_pulse => increase_pulse
        );

    -- BTN2: Decrease brightness
    U_DECREASE : entity work.button_debouncer
        port map (
            clk          => clk,
            reset        => reset_pulse,
            button_in    => btn(2),
            button_pulse => decrease_pulse
        );

    -- Select which RGB channels receive the commands
    inc_r <= increase_pulse when sw = "00" or sw = "11" else '0';
    inc_g <= increase_pulse when sw = "01" or sw = "11" else '0';
    inc_b <= increase_pulse when sw = "10" or sw = "11" else '0';

    dec_r <= decrease_pulse when sw = "00" or sw = "11" else '0';
    dec_g <= decrease_pulse when sw = "01" or sw = "11" else '0';
    dec_b <= decrease_pulse when sw = "10" or sw = "11" else '0';

    -- Red brightness register
    U_RED : entity work.brightness_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            increase_btn   => inc_r,
            decrease_btn   => dec_r,
            duty_cycle => duty_r
        );

    -- Green brightness register
    U_GREEN : entity work.brightness_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            increase_btn   => inc_g,
            decrease_btn   => dec_g,
            duty_cycle => duty_g
        );

    -- Blue brightness register
    U_BLUE : entity work.brightness_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            increase_btn   => inc_b,
            decrease_btn   => dec_b,
            duty_cycle => duty_b
        );

    -- Red PWM
    U_PWM_RED : entity work.pwm_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            duty_cycle => duty_r,
            pwm_out    => led5_r
        );

    -- Green PWM
    U_PWM_GREEN : entity work.pwm_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            duty_cycle => duty_g,
            pwm_out    => led5_g
        );

    -- Blue PWM
    U_PWM_BLUE : entity work.pwm_controller
        port map (
            clk        => clk,
            reset      => reset_pulse,
            duty_cycle => duty_b,
            pwm_out    => led5_b
        );

end rtl;
