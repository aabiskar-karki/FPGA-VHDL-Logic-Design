LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY Lab3_as_e IS
    PORT (
        -- Input (100 MHz clock)
        clk_i        : IN  std_logic;
        -- Reset (active-low in task description, handled in logic)
        rst_n_i      : IN  std_logic;
        -- Pattern and counter clear button (BTN_S4, active-low)
        BTN_S4_i     : IN  std_logic;
        -- Output (IcoBoard LEDs)
        led1_o       : OUT std_logic;
        led2_o       : OUT std_logic;
        led3_o       : OUT std_logic;
        -- 8 LEDs on IcoExp-Board
        led_IcoExp_o : OUT std_logic_vector (7 DOWNTO 0)
    );
END Lab3_as_e;

-- Architecture part to the Project "Lab3"
ARCHITECTURE Lab3_as_a OF Lab3_as_e IS
    -- 5,000,000 count steps @ 100 MHz -> 50 ms period (20 Hz step rate)
    CONSTANT max_cnt_c : integer := 5000000;

    SIGNAL rst_s       : std_logic;
    SIGNAL cnt_delay_s : std_logic;                      -- single pulse for pattern step
    SIGNAL timer_out_s : std_logic_vector (7 DOWNTO 0);  -- LED output pattern
BEGIN
    -- Reset signal
    rst_s <= rst_n_i;

    -- CLOCK DIVIDER PROCESS
    -- Generates a slow enable pulse (cnt_delay_s)
    Delay: PROCESS (clk_i)
        VARIABLE cnt_v : unsigned (27 DOWNTO 0); -- 100,000,000 needs 28 bits
    BEGIN
        IF rising_edge(clk_i) THEN
            IF (rst_s = '1') THEN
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

    -- PATTERN GENERATOR PROCESS (Two-LED traveler: left->right->left)
    Rotate: PROCESS (clk_i)
        VARIABLE pattern_cnt_v : unsigned (3 DOWNTO 0); -- 0..12 steps
    BEGIN
        IF rising_edge(clk_i) THEN
            -- Clear/Reset logic
            IF (rst_s = '1') OR (BTN_S4_i = '0') THEN
                pattern_cnt_v := (OTHERS => '0');
                timer_out_s <= (OTHERS => '0');
            ELSIF (cnt_delay_s = '1') THEN
                -- Increment counter (13 steps: 0..12)
                IF pattern_cnt_v < 12 THEN
                    pattern_cnt_v := pattern_cnt_v + 1;
                ELSE
                    pattern_cnt_v := (OTHERS => '0'); -- restart pattern
                END IF;

                -- Decode to two-LED moving pattern
                CASE pattern_cnt_v IS
                    -- LEFT to RIGHT (Steps 0-6)
                    WHEN "0000" => timer_out_s <= "11000000"; -- pos 1 (leftmost)
                    WHEN "0001" => timer_out_s <= "01100000"; -- pos 2
                    WHEN "0010" => timer_out_s <= "00110000"; -- pos 3
                    WHEN "0011" => timer_out_s <= "00011000"; -- pos 4
                    WHEN "0100" => timer_out_s <= "00001100"; -- pos 5
                    WHEN "0101" => timer_out_s <= "00000110"; -- pos 6
                    WHEN "0110" => timer_out_s <= "00000011"; -- pos 7 (rightmost)

                    -- RIGHT to LEFT (Steps 7-12)
                    WHEN "0111" => timer_out_s <= "00000110"; -- pos 6
                    WHEN "1000" => timer_out_s <= "00001100"; -- pos 5
                    WHEN "1001" => timer_out_s <= "00011000"; -- pos 4
                    WHEN "1010" => timer_out_s <= "00110000"; -- pos 3
                    WHEN "1011" => timer_out_s <= "01100000"; -- pos 2
                    WHEN "1100" => timer_out_s <= "11000000"; -- pos 1 (leftmost)

                    WHEN OTHERS => timer_out_s <= (OTHERS => '0'); -- safety
                END CASE;
            END IF;
        END IF;
    END PROCESS Rotate;

    -- Output pattern to IcoExp-Board LEDs
    led_IcoExp_o <= timer_out_s;

    -- IcoBoard LEDs (status)
    led1_o <= '1';
    led2_o <= '1';
    led3_o <= '1';
END Lab3_as_a;
