----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    14:58:40 12/02/2025 
-- Design Name: 
-- Module Name:    vga_controller - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity vga_controller is
    Port ( clk : in  STD_LOGIC;
           rst : in  STD_LOGIC;
           r : out  STD_LOGIC;
           g : out  STD_LOGIC;
           b : out  STD_LOGIC;
           hs : out  STD_LOGIC;
           vs : out  STD_LOGIC);
end vga_controller;

architecture Behavioral of vga_controller is
-- Timing constants for 640x480 @ 60Hz (25MHz pixel clock)
    constant H_DISPLAY : integer := 640;  -- Horizontal display area
    constant H_FP      : integer := 16;   -- Horizontal front porch
    constant H_SYNC    : integer := 96;   -- Horizontal sync pulse
    constant H_BP      : integer := 48;   -- Horizontal back porch
    constant H_TOTAL   : integer := H_DISPLAY + H_FP + H_SYNC + H_BP;  -- 800
	 
	 constant V_DISPLAY : integer := 480;  -- Vertical display area
    constant V_FP      : integer := 10;   -- Vertical front porch
    constant V_SYNC    : integer := 2;    -- Vertical sync pulse
    constant V_BP      : integer := 33;   -- Vertical back porch
    constant V_TOTAL   : integer := V_DISPLAY + V_FP + V_SYNC + V_BP;  -- 525
	 
	 signal clk25        : STD_LOGIC := '0';      -- 25MHz pixel clock
	 -- Counters for horizontal and vertical positions
    signal h_counter : unsigned(9 downto 0) := (others => '0');
    signal v_counter : unsigned(9 downto 0) := (others => '0');
	 -- Active video area signals
    signal h_active : boolean := false;
    signal v_active : boolean := false;
    signal video_active : boolean := false;
    
    -- Color pattern signals
    signal red, green, blue : STD_LOGIC := '0';
	 
	 
begin
	 -- Clock divider: 50MHz -> 25MHz
    process(clk, rst)
    begin
        if rst = '1' then
            clk25 <= '0';
        elsif rising_edge(clk) then
            clk25 <= not clk25;  -- Toggle every 50MHz cycle = 25MHz
        end if;
    end process;
	 process(clk25,rst)
	 begin
		if rst ='1' then
			h_counter <= (others=>'0');
			v_counter <= (others=>'0');
		elsif rising_edge(clk25) then
			-- Horizontal counter
            if h_counter = H_TOTAL - 1 then
                h_counter <= (others => '0');
                -- Vertical counter
                if v_counter = V_TOTAL - 1 then
                    v_counter <= (others => '0');
                else
                    v_counter <= v_counter + 1;
                end if;
            else
                h_counter <= h_counter + 1;
            end if;
		end if;
		
	end process;
	
	 -- Generate horizontal sync signal
    process(h_counter)
    begin
        if h_counter >= (H_DISPLAY + H_FP) and 
           h_counter < (H_DISPLAY + H_FP + H_SYNC) then
            hs <= '0';  -- Active low sync for VGA
        else
            hs <= '1';
        end if;
    end process;
	 
	 -- Generate vertical sync signal
    process(v_counter)
    begin
        if v_counter >= (V_DISPLAY + V_FP) and 
           v_counter < (V_DISPLAY + V_FP + V_SYNC) then
            vs <= '0';  -- Active low sync for VGA
        else
            vs <= '1';
        end if;
    end process;
	 
	 -- Determine active video region
    h_active <= true when h_counter < H_DISPLAY else false;
    v_active <= true when v_counter < V_DISPLAY else false;
    video_active <= h_active and v_active;
	  -- Example pattern generator (creates colored stripes)
    process(h_counter, v_counter, video_active)
    begin
        if video_active then
            -- Create a simple pattern
            if h_counter < 160 then
                red <= '1'; green <= '0'; blue <= '0';   -- Red stripe
            elsif h_counter < 320 then
                red <= '0'; green <= '1'; blue <= '0';   -- Green stripe
            elsif h_counter < 480 then
					 red <= '0'; green <= '0'; blue <= '1';   -- Blue stripe
            else
                red <= '1'; green <= '1'; blue <= '1';   -- White stripe
            end if;
        else
            -- Black during blanking periods
            red <= '0'; green <= '0'; blue <= '0';
        end if;
    end process;
	 
	 r<=red;
	 b<=blue;
	 g<=green;
	
end Behavioral;

