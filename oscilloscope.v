`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/24/2024 01:49:06 PM
// Design Name: 
// Module Name: VGAController
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
                                                           //Pins clk = W5 ( due to having this 100Mhz integration 
                                                          //pclk = J1 ( due to having this 100Mhz integration 
                                                          //these are the pin assignments on the PMOD JA section. 
                                                          // rst = L2 
                                                          //hsync = H1 on the PMOD JA section 
                                                          //vsync = K2 on the PMOD JA section.
                                                          
                                                          //csb = H1 PMOD JA section //orange
                                                          //rdb = K2 PMOD JA section //white
                                                          // constb = H2 PMOD JA section //green
                                                          // busy = G3 
                 
   module oscilloscope(input clk, input rst, output pclk, output hsync, output vsync, output [3:0] red, output [3:0] green, output [3:0] blue,
    output  convstb, input busy, output  csb, output rdb,input [7:0]data, input switch);
    
    reg [13:0] ctrP; // declare 14-bit clk
    reg [13:0] ctrH; // declare 14-bit clk
    reg [18:0] ctrV; // declare 14-bit clk
    reg [8:0] timing_counter;    //timing signal for DAC 8 bits for the 250 counts
    reg flag;    // checks if busy is true 
    reg [9:0]buffercounter;

    
    
    wire [3:0] red; // declare 4 bit red
    wire [3:0] green; // declare 4-bit green
    wire [3:0] blue; // declare 4 bit blue
    wire pclk;      //local variable for Pclk
    wire hsync;     // hsync output signal
    wire vsync;     //vsync output signal
    
    wire convstb,// Convert Start. time for our DAC
         csb,// Chip Select. This is a logic input. CS is used in conjunction with RD to enable outputs.
         rdb,//Read Pin. This is a logic input
         delaying;
        
    reg [7:0] db; // data buffer for our VGA
    
    
    reg [7:0] buffer[639:0]; // declares 640 for the horizontal elem for the array of 8-bit ints
     
    assign pclk = (ctrP < 14'd2) ? 1'b1 : 1'b0; // uses if/else
        // if the counter is less than 2, set gclk to high 1, else if condition not met set to 0 as we're resetting the ctr       
        // trigger at the positive edge of the clock or active low reset
        
    assign hsync = (ctrH < 14'd96) ? 1'b0 : 1'b1; // this will be for the pulse width, so we will start with being OFF then on after // This is based off the clock of clk                                            
    assign vsync = (ctrV < 19'd2) ? 1'b0 : 1'b1; // this will be for the pulse width, first we're being OFF then ON, were using 
                                                // the Lines of our blue
                                                
   //------------------------------------------------------------------------------------------------------------------------------------------------------------------                                  
    assign convstb = (timing_counter  <= 9'd2) ? 1'b0 : 1'b1;    // this will be the timing for the CONVSTb, be off for 30ns out of the 5000ns period 
    // convstB is RIGHT IT STAYS LIKE THAT!
    
    assign csb = (timing_counter > 9'd449 && timing_counter <= 9'd489) ? 1'b0 : 1'b1; 
    assign rdb = (timing_counter > 9'd449 && timing_counter <= 9'd479) ? 1'b0 : 1'b1;

    //FOR THE PCLK SPEED!! we will use this clock speed for the rest of the differnet Hsync and Vsync
    always @(posedge clk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrP <= 14'd0; // set the register output equal to zero. 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrP < 14'd3) begin
                ctrP <= ctrP + 14'd1;
                // since we need 4 total oscilations from the CLK we will need only 0-3 which is 4 oscillations.  
            end else begin 
                ctrP <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking assignment
            end
        end
    end
    //END FOR PCLK; it has worked before confirmed by Christopher Ruiz-Guerra
                                                
    //FOR THE Hsync SPEED!! we will use this p-clock speed for  Hsync
    always @(posedge pclk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrH <= 14'd0; // set the register outputs equal to zero when the rst isnt triggered.
            ctrV <= 19'd0; 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrH < 14'd799) begin   
                ctrH <= ctrH + 14'd1;
                //we need a frequency of 31.25kHz, so its period will be 32000/ 40 ns = 800 counts!
                // this is the last time we need to create a clock speed. next it's LINES!
                
            end else begin 
                ctrH <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking clk
                
                if (ctrV >= 19'd520)begin //we're resetting we're exceeding our Lines 
                    ctrV <= 19'd0;
                end else begin
                    ctrV <= ctrV +19'd1;
                    // if we're not exceeding our line limit, Vertical counter goes up( or down technically )
                     // by 1.
                end
            end
        end
    end    
    
    //creating a new counter for our timing counter of 500 counts as our period is 5000 ns
always @(posedge clk or negedge rst) begin
    if (~rst) begin // if rst == 0
        timing_counter <= 9'd0; // reset timing counter
        buffercounter <= 10'd0; // reset buffer counter
    end else begin
        if (timing_counter < 9'd499) begin // cycle length of 500
            if (busy == 1'd0 && timing_counter == 9'd470 && switch ==1'd0) begin // if not busy, accept data
                buffer[buffercounter] = data; // store data in buffer
            end
            timing_counter <= timing_counter + 9'd1; // increment timing counter
      
        end else begin
            timing_counter <= 9'd0; // reset timing counter if it reaches 499
            if (buffercounter < 10'd639) begin
                buffercounter <= buffercounter + 10'd1; // increment buffer counter if within bounds
            end else begin
                    buffercounter <= 10'd0; // reset to 0 if out of bounds
            end              
        end
    end
end

  assign green =( ((buffer[ctrH- 14'd144]+10'd31) == ctrV) && (ctrH >= 14'd144 && ctrH <= 14'd784) )? 4'b1111: 4'b0000; 

endmodule

//11 Am chris here, there might be an issue with the busy signal, make sure to delay it by 1 clock, that could explain the bad reads with zeros


//always @(posedge clk or negedge rst) begin      
//    if (~rst) begin
//        timing_counter <= 9'd0;   // Reset the timing counter
//        buffercounter <= 10'd0;   // Reset the buffer counter
//    end else begin
//        if (timing_counter < 9'd499) begin
//            if (timing_counter > 9'd449 && timing_counter <= 9'd479) begin
//                buffer[buffercounter] <= data;  // Store data in buffer 
                
//                // Increment the buffer counter, wrapping around after 640
//                if (buffercounter < 10'd639) begin
//                    buffercounter <= buffercounter + 10'd1;
//                end else begin
//                    buffercounter <= 10'd0;  // Wrap around if counter exceeds 639
//                end
//            end
//            timing_counter <= timing_counter + 9'd1;  // Increment timing counter
//        end else begin
//            timing_counter <= 9'd0;  // Reset the timing counter if it exceeds 499
//        end
//    end
//end


// always @(posedge clk or negedge rst) begin      
//        if (~rst) begin // if rst==0
//            timing_counter<= 9'd0; // set the register output equal to zero. 
//            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
//            buffercounter <=10'd0; // we're restting our timing counter
//        end else begin
        
//            if (timing_counter < 9'd499) begin // numbers our cycle is only 500 long, C.B christopher ruiz (confimed by)
            
//               if(timing_counter > 9'd450 && timing_counter < 9'd481)begin // if we're in the bounds to read
//               buffer[buffercounter]= data;//for now
               
//                       if(buffercounter <= 10'd639)begin
//                            buffercounter <=buffercounter +10'd1;        // lets increment our buffercounter by 1 if within bounds of screen
//                        end else 
//                            buffercounter <=10'd0;      // out of bounds of screen, reset to zero 
//                       end
                       
//            timing_counter <= timing_counter + 9'd1;
//                // since we need 4 total oscilations from the CLK we will need only 0-3 which is 4 oscillations.  
//            end else begin 
//               timing_counter <= 9'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking assignment
               
//            end
//        end
//    end



//almost blue

//always @(posedge clk or negedge rst) begin
//    if (~rst) begin // if rst == 0
//        timing_counter <= 9'd0; // reset timing counter
//        buffercounter <= 10'd0; // reset buffer counter
//    end else begin
//        if (timing_counter < 9'd499) begin // cycle length of 500
//            if (busy == 1'd0) begin // if not busy, accept data
//                buffer[buffercounter] = data; // store data in buffer
//                if (buffercounter < 10'd639) begin
//                    buffercounter <= buffercounter + 10'd1; // increment buffer counter if within bounds
//                end else begin
//                    buffercounter <= 10'd0; // reset to 0 if out of bounds
//                end
//            end
//            timing_counter <= timing_counter + 9'd1; // increment timing counter
//        end else begin
//            timing_counter <= 9'd0; // reset timing counter if it reaches 499
//        end
//    end
//end



