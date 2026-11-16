library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Lab1_e is
    port (
        BTN_S4_i       : in  std_logic;
        BTN_S5_i       : in  std_logic;
        BTN_S3_i       : in  std_logic;
        Shift_S11_i    : in  std_logic;
        GPIO_1_Blue_o  : out std_logic;
        GPIO_1_Red_o   : out std_logic;
        GPIO_1_Green_o : out std_logic;
        GPIO_2_Blue_o  : out std_logic;
        GPIO_2_Green_o : out std_logic;
        GPIO_2_Red_o   : out std_logic;
        led1_o         : out std_logic;
        led2_o         : out std_logic;
        led3_o         : out std_logic
    );
end Lab1_e;

architecture Lab1_a of Lab1_e is
begin
    led1_o <= '1';
    led2_o <= '1';
    led3_o <= '1';

    GPIO_1_Red_o   <= Shift_S11_i;
    GPIO_1_Green_o <= Shift_S11_i;
    GPIO_1_Blue_o  <= Shift_S11_i;

    GPIO_2_Green_o <= '1' when
        (BTN_S3_i = '1' and BTN_S4_i = '0' and BTN_S5_i = '0') or
        (BTN_S3_i = '0' and BTN_S4_i = '1' and BTN_S5_i = '0') or
        (BTN_S3_i = '0' and BTN_S4_i = '0' and BTN_S5_i = '1')
        else '0';

    GPIO_2_Red_o <= '1' when
        (BTN_S3_i = '1' and BTN_S4_i = '1' and BTN_S5_i = '0') or
        (BTN_S3_i = '1' and BTN_S4_i = '0' and BTN_S5_i = '1') or
        (BTN_S3_i = '0' and BTN_S4_i = '1' and BTN_S5_i = '1')
        else '0';

    GPIO_2_Blue_o <= '1' when
        (BTN_S3_i = '1' and BTN_S4_i = '1' and BTN_S5_i = '1')
        else '0';
end Lab1_a;
