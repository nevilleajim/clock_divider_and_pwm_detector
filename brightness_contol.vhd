
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity brightness_controller is
    generic (
        STEP_SIZE : natural := 16
    );
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        increase_btn : in  std_logic;
        decrease_btn : in  std_logic;
        duty_cycle   : out unsigned(7 downto 0)
    );
end brightness_controller;

architecture rtl of brightness_controller is

    signal brightness : unsigned(7 downto 0) :=
        to_unsigned(128, 8);

    signal increase_previous : std_logic := '0';
    signal decrease_previous : std_logic := '0';

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                brightness <= to_unsigned(128, 8);
                increase_previous <= '0';
                decrease_previous <= '0';

            else

                -- Increase brightness on a rising button edge
                if increase_btn = '1' and
                   increase_previous = '0' then

                    if brightness <= to_unsigned(255 - STEP_SIZE, 8) then
                        brightness <= brightness +
                                       to_unsigned(STEP_SIZE, 8);
                    else
                        brightness <= (others => '1');
                    end if;

                -- Decrease brightness on a rising button edge
                elsif decrease_btn = '1' and
                      decrease_previous = '0' then

                    if brightness >= to_unsigned(STEP_SIZE, 8) then
                        brightness <= brightness -
                                       to_unsigned(STEP_SIZE, 8);
                    else
                        brightness <= (others => '0');
                    end if;

                end if;

                increase_previous <= increase_btn;
                decrease_previous <= decrease_btn;

            end if;
        end if;
    end process;

    duty_cycle <= brightness;

end rtl;
