LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY lab5_as_e IS
    PORT (
        -- Clock and Reset
        clk_i          : IN  std_logic;
        rst_n_i        : IN  std_logic;
        -- IcoBoard LEDs
        led1_o         : OUT std_logic;
        led2_o         : OUT std_logic;
        led3_o         : OUT std_logic;
        -- RGB LED (LED6 on Exp-Board)
        gpio_1_red_o   : OUT std_logic;
        gpio_1_green_o : OUT std_logic;
        gpio_1_blue_o  : OUT std_logic;
        -- Dip switches
        s1_icoexp_i    : IN  std_logic_vector(7 DOWNTO 0); -- Controls Red
        s2_icoexp_i    : IN  std_logic_vector(7 DOWNTO 0)  -- Controls Green
    );
END lab5_as_e;

ARCHITECTURE lab5_as_a OF lab5_as_e IS
    -- Constants
    CONSTANT max_cnt_c : integer := 1000;

    -- Signals
    SIGNAL rst_s       : std_logic;
    SIGNAL cnt_delay_s : std_logic;

    -- FSM types
    TYPE pwm_fsm1_t IS (r_low_st, r_high_st);
    TYPE pwm_fsm2_t IS (g_low_st, g_high_st);

    SIGNAL rstate_s, rnextstate_s : pwm_fsm1_t;
    SIGNAL gstate_s, gnextstate_s : pwm_fsm2_t;

    SIGNAL cnt_time_red_s   : unsigned (7 DOWNTO 0);
    SIGNAL cnt_time_green_s : unsigned (7 DOWNTO 0);
BEGIN
    rst_s <= rst_n_i;

    -- Clock Divider (creates slow enable pulse)
    ClockDiv: PROCESS (clk_i)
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
    END PROCESS ClockDiv;

    -- PWM Counters
    Fsm1Count: PROCESS (clk_i)
    BEGIN
        IF rising_edge(clk_i) THEN
            IF rst_s = '1' THEN
                cnt_time_red_s <= (OTHERS => '0');
            ELSIF cnt_delay_s = '1' THEN
                cnt_time_red_s <= cnt_time_red_s + 1;
            END IF;
        END IF;
    END PROCESS Fsm1Count;

    Fsm2Count: PROCESS (clk_i)
    BEGIN
        IF rising_edge(clk_i) THEN
            IF rst_s = '1' THEN
                cnt_time_green_s <= (OTHERS => '0');
            ELSIF cnt_delay_s = '1' THEN
                cnt_time_green_s <= cnt_time_green_s + 1;
            END IF;
        END IF;
    END PROCESS Fsm2Count;

    -- FSM Block 1: Red Channel Next-State Logic
    Fsm1State: PROCESS (rstate_s, cnt_time_red_s, s1_icoexp_i)
    BEGIN
        CASE rstate_s IS
            WHEN r_low_st =>
                IF cnt_time_red_s >= unsigned(s1_icoexp_i) THEN
                    rnextstate_s <= r_high_st;
                ELSE
                    rnextstate_s <= r_low_st;
                END IF;
            WHEN r_high_st =>
                IF cnt_time_red_s >= (255 - unsigned(s1_icoexp_i)) THEN
                    rnextstate_s <= r_low_st;
                ELSE
                    rnextstate_s <= r_high_st;
                END IF;
            WHEN OTHERS =>
                rnextstate_s <= r_low_st;
        END CASE;
    END PROCESS Fsm1State;

    -- FSM Block 1: Green Channel Next-State Logic
    Fsm2State: PROCESS (gstate_s, cnt_time_green_s, s2_icoexp_i)
    BEGIN
        CASE gstate_s IS
            WHEN g_low_st =>
                IF cnt_time_green_s >= unsigned(s2_icoexp_i) THEN
                    gnextstate_s <= g_high_st;
                ELSE
                    gnextstate_s <= g_low_st;
                END IF;
            WHEN g_high_st =>
                IF cnt_time_green_s >= (255 - unsigned(s2_icoexp_i)) THEN
                    gnextstate_s <= g_low_st;
                ELSE
                    gnextstate_s <= g_high_st;
                END IF;
            WHEN OTHERS =>
                gnextstate_s <= g_low_st;
        END CASE;
    END PROCESS Fsm2State;

    -- FSM Block 2: State Register
    FsmSync: PROCESS (clk_i)
    BEGIN
        IF rising_edge(clk_i) THEN
            IF rst_s = '1' THEN
                rstate_s <= r_low_st;
                gstate_s <= g_low_st;
            ELSIF cnt_delay_s = '1' THEN
                rstate_s <= rnextstate_s;
                gstate_s <= gnextstate_s;
            END IF;
        END IF;
    END PROCESS FsmSync;

    -- FSM Block 3: Output Logic (Student 3)
    gpio_1_red_o   <= '1' WHEN rstate_s = r_high_st ELSE '0';
    gpio_1_green_o <= '1' WHEN gstate_s = g_high_st ELSE '0';
    gpio_1_blue_o  <= '1'; -- Blue always ON (Student 3)

    -- IcoBoard LEDs (status)
    led1_o <= '0';
    led2_o <= '1';
    led3_o <= '0';
END lab5_as_a;
