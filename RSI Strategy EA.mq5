#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <SpecialFunctions.mqh>

enum LOT_TYPE{
   FIXED_LOT, // Fixed Lot
   RISK_BASED, // Risk %
};

input int magic = 12162025; // Magic Number
input LOT_TYPE lot_type = FIXED_LOT; // Lot Mode
input double lot = 0.01; // Fixed Lotsize
input double risk = 1; // Risk(%)
input double SL = 0; // Stoploss(Points)
input double TP = 0; // Takeprofit(Points)
input string comment = "RSI Strategy EA"; // Trade Comment

input int rsi_period = 14; // RSI Period
input ENUM_APPLIED_PRICE rsi_applied_price = PRICE_CLOSE; // RSI Applied Price
input double rsi_buy_level = 30; // RSI Buy Level
input double rsi_sell_level = 70; // RSI Sell Level

input bool use_breakeven = true; // Use Breakeven
input double breakeven_at = 200; // Breakeven At(Points)
input double breakeven_extra = 0; // Breakeven Extra(Points)

input bool use_pyramid = true; // Use Pyramid
input double pyramid_start = 500; // Pyramid Start(Points)
input double pyramid_step = 300; // Pyramid Step(Points)

int handle_rsi;

int OnInit(){
   handle_rsi = iRSI(Symbol(),PERIOD_CURRENT,rsi_period,rsi_applied_price);
   
   trade.SetExpertMagicNumber(magic);
   
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){

}

void OnTick(){
   int last_index = lastOrderIndex(Symbol(),magic);
   double Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   double Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);
   
   if(last_index==-1){
      double rsi[];
      CopyBuffer(handle_rsi,0,0,5,rsi);
      ArraySetAsSeries(rsi,true);
      
      double stop = 0; 
      double target = 0;
      
      double volume = lot;
      if(lot_type==RISK_BASED) volume = CalculateMyLotsize(risk, SL/10);
         
      if(rsi[1]<=rsi_buy_level){
         if(SL!=0) stop = Ask - (SL*_Point);
         if(TP!=0) target = Ask + (TP*_Point);
         
         bool res = trade.Buy(volume,Symbol(),Ask,stop,target,comment);
         if(res==false) Print("OrderSend Error #", GetLastError());
      }else if(rsi[1]>=rsi_sell_level){
         if(SL!=0) stop = Bid + (SL*_Point);
         if(TP!=0) target = Bid - (TP*_Point);
         
         bool res = trade.Sell(volume,Symbol(),Bid,stop,target,comment);
         if(res==false) Print("OrderSend Error #", GetLastError());
      }
   }else{
      // BREAKEVEN
      if(use_breakeven) BreakevenManager(breakeven_at/10,breakeven_extra/10);
      
      // PYRAMID
      if(use_pyramid) PyramidingManager(pyramid_start/10, pyramid_step/10);
   }
}

double OnTester(){
   double ret=0.0;

   return(ret);
}
