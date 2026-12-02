
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity button_debouncer is
    generic (
        CLK_FREQ_HZ : positive := 125_000_000;
        DEBOUNCE_MS : positive := 10
    );
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        button_in  : in  std_logic;
        button_pulse : out std_logic
    );
end button_debouncer;

architecture rtl of button_debouncer is

    constant DEBOUNCE_COUNT : positive :=
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    signal sync_1 : std_logic := '0';
    signal sync_2 : std_logic := '0';

    signal stable_button : std_logic := '0';

    signal debouncecount :
        natural range 0 to DEBOUNCE_COUNT - 1 := 0;

    signal pulse_reg : std_logic := '0';

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then

                sync_1 <= '0';
                sync_2 <= '0';
                stable_button <= '0';
                debouncecount <= 0;
                pulse_reg <= '0';

            else

                -- Synchronize asynchronous button input
                sync_1 <= button_in;
                sync_2 <= sync_1;

                pulse_reg <= '0';

                if sync_2 = stable_button then

                    debouncecount <= 0;

                else

                    if debouncecount = DEBOUNCE_COUNT - 1 then

                        stable_button <= sync_2;
                        debouncecount <= 0;

                        -- Generate pulse only when button is pressed
                        if sync_2 = '1' then
                            pulse_reg <= '1';
                        end if;

                    else

                        debouncecount <= debouncecount + 1;

                    end if;

                end if;

            end if;

        end if;
    end process;

    button_pulse <= pulse_reg;

end rtl;
