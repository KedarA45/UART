module counter (count);
int count = 0;

initial begin 
for (i=0;i<100;i++)
begin
count=count+1; 
end



end
endmodule
