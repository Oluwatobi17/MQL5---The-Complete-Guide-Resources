#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
CTrade trade;

#include <Trade\PositionInfo.mqh>
CPositionInfo pinfo;

enum BIAS{
   BUY, // Buy
   SELL, // Sell
};

input int magic = 12202025; // Magic Number
input BIAS direction = BUY; // First Trade Direction
input double lot = 0.01; // Lotsize 
input double TP = 60; // Takeprofit(Pips)
input double hedge_gap = 20; // Hedge Gap(Pips)
input double hedge_lot_multiplier = 2; // Hedge Lot Multiplier
input string comment = "Recovery Zone EA"; // Trade Comment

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
   double hedge = hedge_gap*_Point*10;
   double tp = TP*_Point*10;
   
   if(trade_index==-1){
      if(direction==BUY){
         double buy_sl = Ask - (hedge+tp);
         double buy_tp = Ask + tp;
         bool result = trade.Buy(lot,Symbol(),Ask,buy_sl,buy_tp,comment);
         if(result){
            double new_volume = lot*hedge_lot_multiplier;
            double price = Ask - hedge;
            trade.SellStop(new_volume,price,Symbol(),buy_tp,buy_sl,ORDER_TIME_GTC,0,comment);
         }
      }else if(direction==SELL){
         double sell_sl = Bid + (hedge+tp);
         double sell_tp = Bid - tp;
         bool result = trade.Sell(lot,Symbol(),Bid,sell_sl,sell_tp,comment);
         if(result){
            double new_volume = lot*hedge_lot_multiplier;
            double price = Bid + hedge;
            trade.BuyStop(new_volume,price,Symbol(),sell_tp,sell_sl,ORDER_TIME_GTC,0,comment);
         }
      }
   }else{
      int pending_tot = TotalPendingOrder();
      
      if(pending_tot>0 && TotalFilled()==0){
         DeleteOrders();
         return;
      }
      
      // ADD NEW HEDGE
      if(pending_tot==0 && pinfo.SelectByIndex(trade_index)){
         int order_type = pinfo.PositionType();
         double new_volume = pinfo.Volume()*hedge_lot_multiplier;
         
         if(order_type==POSITION_TYPE_BUY && pinfo.SelectByIndex( lastDirectionIndex(POSITION_TYPE_SELL) )){
            double entry = pinfo.PriceOpen();
            double sl = pinfo.StopLoss();
            double tp = pinfo.TakeProfit();
            trade.SellStop(new_volume,entry,Symbol(),sl,tp,ORDER_TIME_GTC,0,comment);
         }else if(order_type==POSITION_TYPE_SELL && pinfo.SelectByIndex( lastDirectionIndex(POSITION_TYPE_BUY) )){
            double entry = pinfo.PriceOpen();
            double sl = pinfo.StopLoss();
            double tp = pinfo.TakeProfit();
            trade.BuyStop(new_volume,entry,Symbol(),sl,tp,ORDER_TIME_GTC,0,comment);
         }
      }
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
   
   for(int i=OrdersTotal()-1; i>=0; i--){
      ulong ticket = OrderGetTicket(i);
      if(OrderSelect(ticket)==true && OrderGetString(ORDER_SYMBOL)==Symbol() && OrderGetInteger(ORDER_MAGIC)==magic) return i;
   }
   
   return -1;
}

int TotalFilled(){
   int count = 0;
   
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic) count++;
   }
   
   return count;
}

int lastDirectionIndex(int type){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic && type==pinfo.PositionType()) return i;
   }
   
   return -1;
}

int TotalPendingOrder(){
   int count = 0;
   
   for(int i=OrdersTotal()-1; i>=0; i--){
      ulong ticket = OrderGetTicket(i);
      if(OrderSelect(ticket)==true && OrderGetString(ORDER_SYMBOL)==Symbol() && OrderGetInteger(ORDER_MAGIC)==magic) count++;
   }
   
   return count;
}

void DeleteOrders(){
   for(int i=OrdersTotal()-1; i>=0; i--){
      ulong ticket = OrderGetTicket(i);
      if(OrderSelect(ticket)==true && OrderGetString(ORDER_SYMBOL)==Symbol() && OrderGetInteger(ORDER_MAGIC)==magic){
         trade.OrderDelete(ticket);
      }
   }
}