LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY Lab2_as_e IS
    PORT (
        -- Inputs
        clk_i          : IN  std_logic;
        rst_n_i        : IN  std_logic;
        -- Onboard LEDs (IcoBoard)
        led1_o         : OUT std_logic;
        led2_o         : OUT std_logic;
        led3_o         : OUT std_logic;
        -- 8-bit counter output to Exp-Board LEDs
        led_IcoExp_o   : OUT std_logic_vector (7 DOWNTO 0);
        -- RGB LED6 (Additive Method)
        GPIO_Blue_1_o  : OUT std_logic;
        GPIO_Green_1_o : OUT std_logic;
        GPIO_Red_1_o   : OUT std_logic;
        -- RGB LED7 (Subtractive Method)
        GPIO_Blue_2_o  : OUT std_logic;
        GPIO_Green_2_o : OUT std_logic;
        GPIO_Red_2_o   : OUT std_logic
    );
END Lab2_as_e;

ARCHITECTURE Lab2_as_a OF Lab2_as_e IS
    -- Constant for clock division
    CONSTANT max_cnt_c : integer := 5000000; -- FPGA
    -- CONSTANT max_cnt_c : integer := 500;  -- Simulation

    SIGNAL rst_s       : std_logic;
    SIGNAL cnt_delay_s : std_logic;
    SIGNAL timer_out_s : std_logic_vector (7 DOWNTO 0);
BEGIN
    rst_s <= rst_n_i;

    -- Clock Divider (Generate Slow Enable Pulse)
    Delay: PROCESS (clk_i)
        VARIABLE cnt_v : unsigned (27 DOWNTO 0);
    BEGIN
        IF rising_edge(clk_i) THEN
            IF rst_s = '1' THEN
                cnt_v := (OTHERS => '0');
                cnt_delay_s <= '0';
            ELSE
                IF cnt_v = max_cnt_c THEN
                    cnt_v := (OTHERS => '0');
                    cnt_delay_s <= '1';
                ELSE
                    cnt_v := cnt_v + 1;
                    cnt_delay_s <= '0';
                END IF;
            END IF;
        END IF;
    END PROCESS Delay;

    -- 8-bit Counter (Timer)
    Timer: PROCESS (clk_i)
        VARIABLE cnt_time_v : unsigned (7 DOWNTO 0);
    BEGIN
        IF rising_edge(clk_i) THEN
            IF rst_s = '1' THEN
                cnt_time_v := (OTHERS => '0');
            ELSE
                IF cnt_delay_s = '1' THEN
                    cnt_time_v := cnt_time_v + 1;
                END IF;
            END IF;
            timer_out_s <= std_logic_vector(cnt_time_v);
        END IF;
    END PROCESS Timer;

    led_IcoExp_o <= timer_out_s;

    -- Turn off onboard LEDs
    led1_o <= '0';
    led2_o <= '0';
    led3_o <= '0';

    -- LED6 Behaviour (Additive Colour Method)
    -- Green on LED6 (80-84)
    WITH timer_out_s SELECT
        GPIO_Green_1_o <=
            '1' WHEN "01010000" | "01010001" | "01010010" | "01010011" | "01010100",
            '0' WHEN OTHERS;

    -- Red on LED6 (160-164)
    WITH timer_out_s SELECT
        GPIO_Red_1_o <=
            '1' WHEN "10100000" | "10100001" | "10100010" | "10100011" | "10100100",
            '0' WHEN OTHERS;

    -- Blue on LED6 (240-244)
    WITH timer_out_s SELECT
        GPIO_Blue_1_o <=
            '1' WHEN "11110000" | "11110001" | "11110010" | "11110011" | "11110100",
            '0' WHEN OTHERS;

    -- LED7 Behaviour (Subtractive Colour Method)
    -- Red on LED7
    WITH timer_out_s SELECT
        GPIO_Red_2_o <=
            '1' WHEN "10100000" | "10100001" | "10100010" | "10100011" | "10100100"
                   | "11110000" | "11110001" | "11110010" | "11110011" | "11110100",
            '0' WHEN OTHERS;

    -- Green on LED7
    WITH timer_out_s SELECT
        GPIO_Green_2_o <=
            '1' WHEN "01010000" | "01010001" | "01010010" | "01010011" | "01010100"
                   | "11110000" | "11110001" | "11110010" | "11110011" | "11110100",
            '0' WHEN OTHERS;

    -- Blue on LED7
    WITH timer_out_s SELECT
        GPIO_Blue_2_o <=
            '1' WHEN "10100000" | "10100001" | "10100010" | "10100011" | "10100100",
            '0' WHEN OTHERS;

END Lab2_as_a;
