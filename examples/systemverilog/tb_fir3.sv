module tb_fir3;
  logic clk=0, rst=1, valid=0;
  logic signed [7:0] x=0, yr, yt;
  logic vr, vt;
  fir3 #(1) rounded(clk,rst,valid,x,vr,yr);
  fir3 #(0) truncated(clk,rst,valid,x,vt,yt);
  always #5 clk=~clk;
  int a=0,b=0,checked=0,stalls=0;
  // Independent quotient/remainder oracle; no biased shift.
  function automatic int expected(input int s, input bit rounding);
    int q,r;
    begin
      q=s/8;
      r=s%8;
      if(rounding && r>=4) q=q+1;
      if(rounding && r<=-4) q=q-1;
      if(q>127) return 127;
      if(q< -128) return -128;
      return q;
    end
  endfunction
  task automatic trial(input int v,input bit send);
    int sum,pr,pt;
    begin
      @(negedge clk);
      pr=$signed(yr); pt=$signed(yt); valid=send; x=v;
      @(posedge clk); #1;
      if (vr!==send || vt!==send) $fatal(1,"valid mismatch");
      if(send) begin
        sum=3*v+5*a+2*b;
        if($signed(yr)!==expected(sum,1) || $signed(yt)!==expected(sum,0))
          $fatal(1,"sample %0d with history %0d,%0d",v,a,b);
        b=a; a=v; checked++;
      end else begin
        if($signed(yr)!==pr || $signed(yt)!==pt) $fatal(1,"output did not hold");
        stalls++;
      end
    end
  endtask
  initial begin
    @(posedge clk); #1;
    if (vr!==0 || vt!==0 || yr!==0 || yt!==0) $fatal(1,"reset");
    @(negedge clk); rst=0;
    for(int i=-8;i<8;i++) for(int j=-8;j<8;j++) for(int k=-8;k<8;k++) begin
      trial(i,1); trial(j,1); trial(91,0); trial(k,1);
    end
    repeat(3) trial(127,1);
    repeat(3) trial(-128,1);
    $display("PASS: %0d valid comparisons per mode and %0d gaps",checked,stalls);
    $finish;
  end
endmodule
