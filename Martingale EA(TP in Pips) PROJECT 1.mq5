#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <SpecialFunctions.mqh>

input int magic = 12345; // Magic Number
input double lot = 0.01; // Lotsize
input ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT; // Trading Timeframe
input double takeprofit = 10; // Takeprofit(Pips)
input string comment = "Martingale EA"; // Trade Comment

input double gridsize = 30; // Gridsize(Pips)
input double lot_multiplier = 1; // Lot Multiplier
input double martingale_tp = 2; // Martingale TP(Pips)

input int k_period = 5; // K Period
input int d_period = 3; // D Period
input int slowing = 3; // Slowing
input ENUM_MA_METHOD stoch_method = MODE_SMMA; // Stochastic Method
input ENUM_STO_PRICE stoch_price = STO_LOWHIGH; // Stochastic Price
input double stoch_buy_level = 20; // Stochastic Buy Level
input double stoch_sell_level = 80; // Stochastic Sell Level

int handle_stoch;

int OnInit(){
   handle_stoch = iStochastic(Symbol(),timeframe,k_period,d_period,slowing,stoch_method,stoch_price);
   
   trade.SetExpertMagicNumber(magic);
   
   return(INIT_SUCCEEDED);

}

void OnDeinit(const int reason){

}

void OnTick(){
   int trade_index = lastOrderIndex(Symbol(),magic);
   double Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   double Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);
   
   if(trade_index==-1){
      double main_line[];
      double signal_line[];
      CopyBuffer(handle_stoch,0,0,5,main_line);
      CopyBuffer(handle_stoch,1,0,5,signal_line);
      ArraySetAsSeries(main_line,true);
      ArraySetAsSeries(signal_line,true);
      
      double target = 0;
      
      // BUY SIGNAL
      if(main_line[1]<=stoch_buy_level && main_line[1]>signal_line[1] && main_line[2]<signal_line[2]){
         if(takeprofit!=0) target = Ask + (takeprofit*_Point*10);
         
         trade.Buy(lot,Symbol(),Ask,0,target,comment);
      }else if(main_line[1]>=stoch_sell_level && main_line[1]<signal_line[1] && main_line[2]>signal_line[2]){
         if(takeprofit!=0) target = Bid - (takeprofit*_Point*10);
         
         trade.Sell(lot,Symbol(),Bid,0,target,comment);
      }
   }else{
      // MARTINGALE OPERATION
      ulong ticket = PositionGetTicket(trade_index);
      if(PositionSelectByTicket(ticket)){
         ENUM_POSITION_TYPE pos_type = PositionGetInteger(POSITION_TYPE);
         double entry_price = PositionGetDouble(POSITION_PRICE_OPEN);
         double grid = -1*gridsize*_Point*10; // 10*0.00001*10*-1 -> -0.0010 (EURUSD)
         double new_volume = PositionGetDouble(POSITION_VOLUME)*lot_multiplier;
         
         if(pos_type==POSITION_TYPE_BUY && (Ask-entry_price)<=grid){
            bool result = trade.Buy(new_volume,Symbol(),Ask,0,0,comment);
            if(result==false) Print("Martingale Failed! OrderSend Error #", GetLastError());
            
            if(result){
               double new_tp = AveragePrice(POSITION_TYPE_BUY) + (martingale_tp*_Point*10);
               for(int i=PositionsTotal()-1; i>=0; i--){
                  ulong ticket = PositionGetTicket(i);
                  if(PositionSelectByTicket(ticket) && PositionGetInteger(POSITION_MAGIC)==magic && PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY && PositionGetDouble(POSITION_TP)!=new_tp){
                     bool res = trade.PositionModify(ticket,PositionGetDouble(POSITION_SL),new_tp);
                     if(res==false) Print("Martingale Modification failed! #", GetLastError());
                  }
               }
            }
         }else if(pos_type==POSITION_TYPE_SELL && (entry_price-Bid)<=grid){
            bool result = trade.Sell(new_volume,Symbol(),Bid,0,0,comment);
            if(result==false) Print("Martingale Failed! OrderSend Error #", GetLastError());
            
            if(result){
               double new_tp = AveragePrice(POSITION_TYPE_SELL) - (martingale_tp*_Point*10);
               
               for(int i=PositionsTotal()-1; i>=0; i--){
                  ulong ticket = PositionGetTicket(i);
                  
                  if(PositionSelectByTicket(ticket) && PositionGetInteger(POSITION_MAGIC)==magic && PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_SELL && PositionGetDouble(POSITION_TP)!=new_tp){
                     bool res = trade.PositionModify(ticket,PositionGetDouble(POSITION_SL),new_tp);
                     if(res==false) Print("Martingale Modification failed! #", GetLastError());
                  }
               }
            }
         }
      }
   }
}

double OnTester(){
   double ret=0.0;

   return(ret);
}

double TotalProfitOrLoss(){
   double profit = 0;
   
   for(int i=PositionsTotal()-1; i>=0; i--){
      ulong ticket = PositionGetTicket(i);
      if(ticket>0 && PositionSelectByTicket(ticket) && PositionGetInteger(POSITION_MAGIC)==magic){
         profit += PositionGetDouble(POSITION_PROFIT);
      }
   }
   
   return profit;
}

// Summation of (OpenPrice X Lotsize) / Summation of Lotsize

double AveragePrice(ENUM_POSITION_TYPE type){
   double total_operation = 0;
   double total_lotsize = 0;
   
   for(int i=PositionsTotal()-1; i>=0; i--){
      ulong ticket = PositionGetTicket(i);
      if(PositionSelectByTicket(ticket) && PositionGetInteger(POSITION_MAGIC)==magic && PositionGetInteger(POSITION_TYPE)==type){
         total_operation += (PositionGetDouble(POSITION_PRICE_OPEN) * PositionGetDouble(POSITION_VOLUME));
         total_lotsize += PositionGetDouble(POSITION_VOLUME);
      }
   }
   
   if(total_lotsize==0) return 0;
   
   return total_operation/total_lotsize;
}