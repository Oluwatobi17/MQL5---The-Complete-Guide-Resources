#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
CTrade trade;

#include <Trade\PositionInfo.mqh>
CPositionInfo pinfo;

input int magic = 12252025; // Magic Number
input double lot = 0.01; // Lotsize
input double gridsize = 50; // Gridsize(Pips)
input double TP = 0.5; // Takeprofit($)
input string comment = "Grid Trading EA"; // Trade Comment

double initial_balance = AccountInfoDouble(ACCOUNT_BALANCE);

int OnInit(){
   trade.SetExpertMagicNumber(magic);
   
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){

}

void OnTick(){
   int trade_index = lastOrderIndex();
   double Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   double Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);
   
   if(trade_index==-1){
      if(PlaceBuyAndSell()) initial_balance = AccountInfoDouble(ACCOUNT_BALANCE);
   }else{
      double grid = gridsize*_Point*10;
      
      // PLACING NEW POSITIONS AT GRIDSIZE
      if(pinfo.SelectByIndex(trade_index)){
         double distance_moved = MathAbs( pinfo.PriceCurrent() - pinfo.PriceOpen() );
         
         if(distance_moved>=grid){
            CloseProfitableTrades();
            PlaceBuyAndSell();
         }
      }
      
      // EXIT
      double profit = AccountInfoDouble(ACCOUNT_EQUITY) - initial_balance;
      if(profit>TP) CloseAllTrades();
   }
}

double OnTester(){
   double ret=0.0;

   return(ret);
}

int lastOrderIndex(){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic) return i;
   }
   
   return -1;
}

bool PlaceBuyAndSell(){
   bool result = trade.Buy(lot,Symbol(),0,0,0,comment);
   if(result){
      return trade.Sell(lot,Symbol(),0,0,0,comment);
   }
   
   return false;
}

void CloseAllTrades(){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic){
         long ticket = pinfo.Ticket();
         bool response = trade.PositionClose(ticket);
      }
   }
}

void CloseProfitableTrades(){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic){
         long ticket = pinfo.Ticket();
         double profit = pinfo.Profit() + pinfo.Commission() + pinfo.Swap();
         
         if(profit>0){
            bool response = trade.PositionClose(ticket);
         }
      }
   }
}