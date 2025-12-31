#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
CTrade trade;

#include <Trade\PositionInfo.mqh>
CPositionInfo pinfo;

input double max_drawdown = 2; // Maximum Drawdown(%)
input double profit_limit = 1; // Profit Limit(%)

int OnInit(){
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){

}

void OnTick(){
   double dd_target = (max_drawdown/100)*AccountInfoDouble(ACCOUNT_BALANCE)*-1; // $10,000 -> max dd ->-$200
   double profit_target = (profit_limit/100)*AccountInfoDouble(ACCOUNT_BALANCE); // $10,000 -> profit tp -> $100
   
   // MAX DRAWDOWN
   if(TotalProfit()<=dd_target){
      CloseAllTrades();
   }
   
   // PROFIT TAKING
   if(TotalProfit()>=profit_target){
      CloseAllTrades();
   }
}


double TotalProfit(){
   double profit = 0;
   
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i)) profit += pinfo.Profit()+pinfo.Commission()+pinfo.Swap();
   }
   
   return profit;
}

void CloseAllTrades(){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i)) trade.PositionClose(pinfo.Ticket());
   }
}