class scoreboard;
  mailbox mon2scb;
  int no_trans;
  bit [31:0] ref_q[$];
  
  function new(mailbox mon2scb);
    this.mon2scb = mon2scb;
  endfunction 
  
  task main;
    forever begin
      transaction trans;
      bit [31:0] expected;
      mon2scb.get(trans);
      if (trans.wr_en) begin
        if (ref_q.size() < 32) begin
          ref_q.push_back(trans.data_in);
        end
      end
      if (trans.rd_en) begin
        if (ref_q.size() > 0) begin
          expected = ref_q.pop_front();
          if (trans.data_op == expected) begin
            $display("[SCB] PASS: expected=%0h actual=%0h", expected, trans.data_op);
          end
          else begin
            $display("[SCB] FAIL: expected=%0h actual=%0h", expected, trans.data_op);
          end
        end
        else begin
          $display("[SCB] READ ignored (FIFO empty)");
        end
      end
      if (trans.full) begin
        $display("[SCB] fifo is full");
      end
      if (trans.empty) begin
        $display("[SCB] fifo is empty");
      end
      no_trans++;
    end
  endtask
endclass
