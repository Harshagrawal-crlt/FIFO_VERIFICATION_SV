module fifo(data_op,full,empty,data_in,wr_en,rd_en,clk,rst);
  
  input [31:0] data_in;
  input rst, wr_en, rd_en, clk;
  output reg [31:0] data_op;
  output reg full, empty;
  reg [31:0] ram [0:31];
  reg [4:0] wr_ptr;
  reg [4:0] rd_ptr;
  reg [5:0] count;
  
  always @(posedge clk) begin
    if (rst) begin
      data_op <= 32'b0;
      wr_ptr  <= 5'd0;
      rd_ptr  <= 5'd0;
      count   <= 6'd0;
      full    <= 1'b0;
      empty   <= 1'b1;
    end
    else if ((wr_en == 1'b1) && (~full) && (rd_en == 1'b0)) begin
      ram[wr_ptr] <= data_in;
      wr_ptr      <= wr_ptr + 5'd1;
      count       <= count + 6'd1;
      empty       <= 1'b0;
      if (count == 6'd31)
        full <= 1'b1;
    end
    else if ((rd_en == 1'b1) && (~empty) && (wr_en == 1'b0)) begin
      data_op <= ram[rd_ptr];
      rd_ptr  <= rd_ptr + 5'd1;
      count   <= count - 6'd1;
      full    <= 1'b0;
      if (count == 6'd1)
        empty <= 1'b1;
    end
  end
endmodule
