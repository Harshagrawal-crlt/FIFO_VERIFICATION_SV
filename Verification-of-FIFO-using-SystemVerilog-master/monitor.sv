`define MONITOR_IF vif_fifo.MONITOR.monitor_cb
class monitor; 
  virtual fifo_intf vif_fifo;
  mailbox mon2scb;
  
  function new(virtual fifo_intf vif_fifo,mailbox mon2scb);
    this.vif_fifo = vif_fifo;
    this.mon2scb = mon2scb;
  endfunction
  
  task main;
    forever begin
      transaction trans;
      @(posedge vif_fifo.clk);
      if (`MONITOR_IF.wr_en) begin
        trans = new();
        trans.wr_en   = `MONITOR_IF.wr_en;
        trans.data_in = `MONITOR_IF.data_in;
        trans.full    = `MONITOR_IF.full;
        trans.empty   = `MONITOR_IF.empty;
        $display("\t [MON] WR_EN = %0h \t DATA IN = %0h", trans.wr_en, trans.data_in);
        mon2scb.put(trans);
      end
      else if (`MONITOR_IF.rd_en) begin
        trans = new();
        trans.rd_en = `MONITOR_IF.rd_en;
        @(posedge vif_fifo.clk);
        trans.data_op = `MONITOR_IF.data_op;
        trans.full    = `MONITOR_IF.full;
        trans.empty   = `MONITOR_IF.empty;
        $display("\t [MON] RD_EN = %0h \t DATA OUT = %0h", trans.rd_en, trans.data_op);
        mon2scb.put(trans);
      end
    end
  endtask
endclass
  
