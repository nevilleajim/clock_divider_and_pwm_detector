----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/13/2026 05:02:06 AM
-- Design Name: 
-- Module Name: clock_divider_and_pwm_detector_tb - rtl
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

entity clock_divider_and_pwm_detector_tb is
--  Port ( );
end clock_divider_and_pwm_detector_tb;

architecture rtl of clock_divider_and_pwm_detector_tb is

    constant C_CLK_FREQ     : integer := 1_000;
    constant C_PWM_FREQ     : integer := 10;
    constant C_PWM_BITS     : integer := 4;
    
    constant CLK_PERIOD     : time    := 1ms;
    
    signal clk              : std_logic := '0';
    signal reset            : std_logic := '1';
    signal duty_cycle       : unsigned(C_PWM_BITS - 1 downto 0) := (others => '0');
    signal pwm_out          : std_logic;
    signal clk_div          : std_logic;

begin

    clk     <= not clk after CLK_PERIOD / 2;
    
    uut : entity work.pmw_detector
        generic map (
            CLK_FREQ_HZ     => C_CLK_FREQ,
            PWM_FREQ_HZ     => C_PWM_FREQ,
            PWM_RES_BITS    => C_PWM_BITS
          )
          port map( 
            clk             => clk,
            reset           => reset,
            duty_cycle      => duty_cycle,
            pwm_out         => pwm_out,
            clk_div_out     => clk_div
          );
          
    p_stim : process
    begin
        wait for CLK_PERIOD * 5;
        reset           <= '0';
        
        -- Test 1: 0% duty cycle
        duty_cycle      <= to_unsigned(0, C_PWM_BITS);
        wait for CLK_PERIOD * 200;
        assert pwm_out = '0'
            report "FAIL: 0% DUTY SHOULD KEEP PWM_OUT LOW"
            severity error;
        
        -- Test 2: 50% duty cycle
        duty_cycle      <= to_unsigned(8, C_PWM_BITS);
        wait for CLK_PERIOD * 500;
        
        -- Test 3: 100% duty
        duty_cycle      <= to_unsigned(15, C_PWM_BITS);
        wait for CLK_PERIOD * 200;
        assert pwm_out = '1'
            report "FAIL: near 100% duty should keep pwm_out high"
            severity error;
        
        -- Test 4 Dynamic change 
        for i in 0 to 15 loop
            duty_cycle  <= to_unsigned(i, C_PWM_BITS);
            wait for CLK_PERIOD * 120;
        end loop;
        
        report "PWM testbench complete - inspect waveforms for duty cycle";
        wait;
        
    end process p_stim;

end rtl;
