
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_pwm_controller is
end tb_pwm_controller;

architecture sim of tb_pwm_controller is

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';
    signal duty_cycle : unsigned(7 downto 0) :=
                        to_unsigned(128, 8);

    signal pwm_out : std_logic;

begin

    -- 10 ns simulation clock
    clk <= not clk after 5 ns;

    UUT : entity work.pwm_controller
        generic map (
            CLK_FREQ_HZ  => 256_000,
            PWM_FREQ_HZ  => 1_000,
            PWM_RES_BITS => 8
        )
        port map (
            clk        => clk,
            reset      => reset,
            duty_cycle => duty_cycle,
            pwm_out    => pwm_out
        );

    stimulus : process
    begin

        -- Hold reset
        reset <= '1';
        wait for 50 ns;

        -- Release reset
        reset <= '0';

        -- Observe 50% PWM
        wait for 2 ms;

        -- Change brightness to 25%
        duty_cycle <= to_unsigned(64, 8);
        wait for 2 ms;

        -- Change brightness to 75%
        duty_cycle <= to_unsigned(192, 8);
        wait for 2 ms;

        -- Turn LED off
        duty_cycle <= to_unsigned(0, 8);
        wait for 2 ms;

        -- Full brightness
        duty_cycle <= to_unsigned(255, 8);
        wait for 2 ms;

        report "PWM simulation completed" severity note;

        wait;
    end process;

end sim;
