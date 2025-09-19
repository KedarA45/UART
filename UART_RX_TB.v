`timescale 1ns/10ps

module UART_RX_TB();
  parameter CLOCK_PERIOD_NS = 40;
  parameter CLKS_PER_BIT    = 217;//freq/baud rate=25000000/115200~=217
  parameter BIT_PERIOD      = 8600; // 1/ baud rate=1/115200 ~= 8600n and 40*217~8600
  
  reg r_Clock = 0;
  reg r_RX_Serial = 1;
  wire [7:0] o_RX_Byte;
  wire [7:0] f_RX_Byte;
  reg[7:0] temp;
  
    UART_RX #(.CLKS_PER_BIT(CLKS_PER_BIT)) UART_RX_INST
    (.i_Clock(r_Clock),
     .i_RX_Serial(r_RX_Serial),
     .o_RX_DV(),
     .o_RX_Byte(o_RX_Byte)
     );
//   //for diffrent clk period
//   UART_RX #(.CLKS_PER_BIT(CLKS_PER_BIT)) f_UART_RX_INST
//     (.i_Clock(r_Clock),
//      .i_RX_Serial(r_RX_Serial),
//      .o_RX_DV(),
//      .o_RX_Byte(f_RX_Byte)
//      );
  

  // Takes in input byte and serializes it 
  task send_txn;
    input [7:0] i_Data;
    integer     ii;
    begin
      
      // Send Start Bit
      r_RX_Serial <= 1'b0;
      #(BIT_PERIOD);
      //#1000;
      
      // Send Data Byte
      for (ii=0; ii<8; ii=ii+1)
        begin
          r_RX_Serial <= i_Data[ii];
          #(BIT_PERIOD);
        end
      
      // Send Stop Bit
      r_RX_Serial <= 1'b1;
      #(BIT_PERIOD);
     end
  endtask 
  
    task send_txn_wo_stop;
    input [7:0] i_Data;
    integer     ii;
    begin
      
      // Send Start Bit
      r_RX_Serial <= 1'b0;
      #(BIT_PERIOD);
      //#1000;
      
      // Send Data Byte
      for (ii=0; ii<8; ii=ii+1)
        begin
          r_RX_Serial <= i_Data[ii];
          #(BIT_PERIOD);
        end
      
      // Send Stop Bit
      r_RX_Serial <= 1'b0;
      #(BIT_PERIOD);
     end
  endtask 
  
  
   task send_txn_wo_start;
    input [7:0] i_Data;
    integer     ii;
    begin
      
      // Send Start Bit
      r_RX_Serial <= 1'b1;
      #(BIT_PERIOD);
      //#1000;
      
      // Send Data Byte
      for (ii=0; ii<8; ii=ii+1)
        begin
          r_RX_Serial <= i_Data[ii];
          #(BIT_PERIOD);
        end
      
      // Send Stop Bit
      r_RX_Serial <= 1'b0;
      #(BIT_PERIOD);
     end
  endtask 
  
  

  
  always
    #(CLOCK_PERIOD_NS/2) r_Clock <= !r_Clock;

  
  // Main Testing:
  initial
    begin
      // Send a command to the UART (exercise Rx)
     @(posedge r_Clock);

      //Normal write operation     
      send_txn(8'hab);
      if (o_RX_Byte ===8'hab)//
        $display("Normal Write:Test Passed ");
      else begin
        $display("Normal Write:Test Failed - Incorrect Byte Received");
        $display("Exp:8'hab,Act:%h",o_RX_Byte);
      end
      
      //Transaction without stop bit
      @(posedge r_Clock);
      send_txn_wo_stop(8'hcc);
      if (o_RX_Byte ===8'hcc)//
        $display("Normal Write:Test Passed ");
      else begin
        $display("Normal Write:Test Failed - Incorrect Byte Received");
        $display("Exp:8'hcc,Act:%h",o_RX_Byte);
      end
      
      
      @(posedge r_Clock);
      //Random Normal write operation     
      temp=$urandom;
      send_txn(temp);
      if (o_RX_Byte ===temp)//
        $display("Normal Write(random):Test Passed ");
      else begin
        $display("Normal Write(random):Test Failed - Incorrect Byte Received");
        $display("Exp:%h,Act:%h",temp,o_RX_Byte);
      end
      
      
      @(posedge r_Clock);
      //data without start bit ==0
      send_txn_wo_start(8'haa);
      if (o_RX_Byte ===8'haa)//
        $display("Witout start bit:Test Passed ");
      else begin
        $display("Witout start bit:Test Failed - Incorrect Byte Received");
        $display("Exp:8'haa,Act:%h",o_RX_Byte);
      end
      
      
      @(posedge r_Clock);
      //data with 'x' bits 
      send_txn(8'hax);
      if (o_RX_Byte ===8'hax)//
        $display("With don't care bits:Test Passed ");
      else begin
        $display("With don't care bits:Test Failed - Incorrect Byte Received");
      $display("Exp:8'hax,Act:%h",o_RX_Byte);
      end
      
    $finish();
    end
  
  initial 
  begin
    $dumpfile("dump.vcd");
    $dumpvars(0);
  end
  
endmodule

