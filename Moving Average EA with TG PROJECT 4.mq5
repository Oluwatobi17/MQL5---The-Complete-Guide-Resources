#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"

#include <SpecialFunctions.mqh>

input int magic = 12082025; // Magic Number
input double fixed_lot = 0.01; // Trade Lotsize
input double SL = 0; // Stoploss(Pips)
input double TP = 0; // Takeaprofit(Pips)
input bool close_at_opposite_signal = true; // Close At Opposite Signal
input bool send_telegram_signal = true; // Send Telegram Signal
input string TelegramBotToken = "7967370169:AAGcTMtUYs3FxDOeS7O3jE8VUvyiVT_4Jog"; // Telegram Bot Token
input long TelegramChatID = -1003549657311; // Telegram Chat ID
input string comment = "MA EA"; // Trade Comment

input string indicator_pathname = "MA Crossover.ex5";
input int fast_ma_period = 50; // Fast MA Period
input ENUM_MA_METHOD fast_ma_method = MODE_EMA; // Fast MA Method
input ENUM_APPLIED_PRICE fast_price = PRICE_CLOSE; // Fast MA Applied Price

input int slow_ma_period = 100; // Slow MA Period
input ENUM_MA_METHOD slow_ma_method = MODE_EMA; // Slow MA Method
input ENUM_APPLIED_PRICE slow_price = PRICE_CLOSE; // Slow MA Applied Price

input bool use_trailing = true; // Use Trailing
input double trailing_start = 20; // Trailing Start(Pips)
input double trailing_step = 20; // Trailing Step(Pips)

int handle_ma_crossover;

int OnInit(){ // FIRST THING TO DO
   handle_ma_crossover = iCustom(Symbol(),PERIOD_CURRENT,indicator_pathname,fast_ma_period,fast_ma_method,fast_price,slow_ma_period,slow_ma_method,slow_price);
   
   trade.SetExpertMagicNumber(magic);

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){
   // WHAT YOU WANT TO DO AT THE LAST MINUTE
}

void OnTick(){
   int last_index = lastOrderIndex();
   double Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   double Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);
   double buy_buffer[];
   double sell_buffer[];
   CopyBuffer(handle_ma_crossover,0,0,5,buy_buffer);
   CopyBuffer(handle_ma_crossover,1,0,5,sell_buffer);
   ArraySetAsSeries(buy_buffer,true);
   ArraySetAsSeries(sell_buffer,true);
   
   if(last_index==-1){
      double stop = 0;
      double target = 0;
      
      if(buy_buffer[1]!=0){
         if(SL!=0) stop = Ask - (SL*_Point*10);
         if(TP!=0) target = Ask + (TP*_Point*10);
         
         bool response = trade.Buy(fixed_lot,Symbol(),Ask,stop,target,comment);
         
         if(response==false) Print("OrderSend Error #", GetLastError());
         
         if(send_telegram_signal) SendTelegramMsg("Buy at "+Ask);
      }else if(sell_buffer[1]!=0){
         if(SL!=0) stop = Bid + (SL*_Point*10);
         if(TP!=0) target = Bid - (TP*_Point*10);
         
         bool response = trade.Sell(fixed_lot,Symbol(),Bid,stop,target,comment);
         
         if(response==false) Print("OrderSend Error #", GetLastError());
         
         if(send_telegram_signal) SendTelegramMsg("Sell at "+Bid);
      }
   }else{
      if(close_at_opposite_signal){
         ulong ticket = PositionGetTicket(last_index);
         if(PositionSelectByTicket(ticket)){
            if(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY && sell_buffer[1]!=0) trade.PositionClose(ticket);
            else if(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_SELL && buy_buffer[1]!=0) trade.PositionClose(ticket);
         }
      }
      
      // TRAILING
      if(use_trailing) TrailingManager(trailing_start, trailing_step);
   }
}

double OnTester(){

   double ret=0.0;

   return(ret);

}

int lastOrderIndex(){
   for(int i=PositionsTotal()-1; i>=0; i++){
      ulong ticket = PositionGetTicket(i);
      if(PositionSelectByTicket(ticket) && PositionGetString(POSITION_SYMBOL)==Symbol() && PositionGetInteger(POSITION_MAGIC)==magic){
         return i;
      }
   }
   
   return -1;
}

//void SendTelegramMsg(string message){
//   // https://api.telegram.org/bot<TELEGRAM_BOT_TOKEN>/sendMessage?chat_id=<CHAT_ID>&text=<MESSAGE>
//   
//   string url = "https://api.telegram.org/bot" + TelegramBotToken + "/sendMessage?chat_id="+TelegramChatID+"&text="+message;
//   
//   char data[];
//   char result[];
//   string result_header;
//   
//   int res = WebRequest("GET",url,NULL,NULL,10000,data,10000,result,result_header);
//   Alert("Response is ", url);
//}

void SendTelegramMsg(string msg){
   string url = "https://api.telegram.org/bot" + TelegramBotToken + "/sendMessage?chat_id=" + TelegramChatID + "&text=" + msg;
   
   string result; string cookie=NULL;
   char post[],resultt[];
   
   int res = WebRequest("GET",url,cookie,NULL,10000,post,10000,resultt,result);
   Print("res ", res);
}