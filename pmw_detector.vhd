----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/09/2026 01:01:10 AM
-- Design Name: 
-- Module Name: pmw_detector - rtl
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
use IEEE.MATH_REAL.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity pmw_detector is
  generic (
    CLK_FREQ_HZ     : integer := 100_000_000;
    PWM_FREQ_HZ     : integer := 1_000;
    PWM_RES_BITS    : integer := 8
  );
  Port ( 
    clk             : in std_logic;
    reset           : in std_logic;
    duty_cycle      : in unsigned(PWM_RES_BITS - 1 downto 0);
    pwm_out         : out std_logic;
    clk_div_out     : out std_logic
  );
end pmw_detector;

architecture rtl of pmw_detector is

    constant PWM_PERIOD     : integer := 2 ** PWM_RES_BITS;
    constant PRESCALE_MAX   : integer := CLK_FREQ_HZ / (PWM_FREQ_HZ * PWM_PERIOD);
    constant PRESC_BITS     : integer := integer(ceil(log2(real(PRESCALE_MAX + 1))));
    
    signal presc_count       : unsigned(PRESC_BITS - 1 downto 0);
    signal pwm_count        : unsigned(PWM_RES_BITS - 1 downto 0);
    signal ce               : std_logic;
    signal clk_div_reg      : std_logic;

begin

    p_prescaler : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                presc_count  <= (others => '0');
                ce          <= '0';
                clk_div_reg <= '0';
            else
                ce          <= '0';
                
                if presc_count = PRESCALE_MAX -1 then
                    presc_count     <= (others => '0');
                    ce              <= '1';
                    clk_div_reg     <= not clk_div_reg;
                else
                    presc_count     <= presc_count + 1;
                end if;
            end if;
         end if;
     end process p_prescaler;
     
     clk_div_out    <= clk_div_reg;
     
     p_pwm_counter : process(clk)
     begin
        if rising_edge(clk) then
            if reset = '1' then
                pwm_count       <= (others => '0');
            elsif ce = '1' then
                pwm_count       <= pwm_count + 1;
            end if;
        end if;
     end process p_pwm_counter;
     
     p_comparator : process(pwm_count, duty_cycle)
     begin
        if pwm_count < duty_cycle then
            pwm_out <= '1';
        else
            pwm_out <= '0';
        end if;
     end process p_comparator;

end rtl;
