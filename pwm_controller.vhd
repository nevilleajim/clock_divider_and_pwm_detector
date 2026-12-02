----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/01/2026 02:40:10 PM
-- Design Name: 
-- Module Name: pwm_controller - rtl
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity pwm_controller is
    generic(
        CLK_FREQ_HZ     : positive := 125_000_000;
        PWM_FREQ_HZ     : positive := 1_000;
        PWM_RES_BITS    : positive := 8
    );
     Port ( 
        clk         : in std_logic;
        reset       : in std_logic;
        duty_cycle  : in unsigned(PWM_RES_BITS - 1 downto 0);
        pwm_out     : out std_logic
     );
end pwm_controller;

architecture rtl of pwm_controller is

    constant PWM_PERIOD     : positive := 2 ** PWM_RES_BITS;
    constant PRESCALE_MAX   : positive := CLK_FREQ_HZ / (PWM_FREQ_HZ * PWM_PERIOD);
    
    signal presc_count      : natural range 0 to PRESCALE_MAX -1 := 0;
    signal pwm_count        : unsigned(PWM_RES_BITS - 1 downto 0) := (others => '0');
    
begin

    assert DUTY_CYCLE < PWM_PERIOD
        report "DUTY_CYCLE must be less than PWM_PERIOD"
        severity failure;
    
    assert PRESCALE_MAX >= 1
        report "Clock frequency is too low for the selected PWM settings"
        severity failure;
    
    p_pwm_counter : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                presc_count     <= 0;
                pwm_count       <= (others => '0');
            
            else
                if presc_count = PRESCALE_MAX - 1 then
                    presc_count <= 0;
                    pwm_count   <= pwm_count + 1;
                
                else
                    presc_count <= presc_count + 1;
                end if;
            end if;
         end if;
    end process p_pwm_counter;
    
    pwm_out <= '1' when pwm_count < duty_cycle else '0';

end rtl;
