#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots 4

#property indicator_label1 "Buy TP"
#property indicator_type1 DRAW_LINE
#property indicator_width1 1
#property indicator_color1 clrAliceBlue

#property indicator_label2 "Sell TP"
#property indicator_type2 DRAW_LINE
#property indicator_width2 1
#property indicator_color2 clrAliceBlue

#property indicator_label3 "Buy SL"
#property indicator_type3 DRAW_LINE
#property indicator_width3 1
#property indicator_color3 clrRed

#property indicator_label4 "Sell SL"
#property indicator_type4 DRAW_LINE
#property indicator_width4 1
#property indicator_color4 clrRed


double BuyTP[];
double SellTP[];
double BuySL[];
double SellSL[];

input int atr_period = 14; // ATR Period
input double sl_multiplier = 2; // Stoploss Multiplier
input double tp_multiplier = 2; // Takeprofit Multiplier

int handle_atr;

int OnInit(){
   SetIndexBuffer(0, BuyTP);
   SetIndexBuffer(1, SellTP);
   SetIndexBuffer(2, BuySL);
   SetIndexBuffer(3, SellSL);
   
   ArraySetAsSeries(BuyTP,true);
   ArraySetAsSeries(SellTP,true);
   ArraySetAsSeries(BuySL,true);
   ArraySetAsSeries(SellSL,true);
   
   handle_atr = iATR(Symbol(),PERIOD_CURRENT,atr_period);
   
   return(INIT_SUCCEEDED);
}

int OnCalculate(const int32_t rates_total,
                const int32_t prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int32_t &spread[])
  {
   if(prev_calculated==0){
      ArrayInitialize(BuyTP, 0);
      ArrayInitialize(SellTP, 0);
      ArrayInitialize(BuySL, 0);
      ArrayInitialize(SellSL, 0);
   }
   int limit = rates_total - atr_period - 1;
   
   double atr[];
   CopyBuffer(handle_atr,0,0,limit,atr);
   ArraySetAsSeries(atr, true);
   
   for(int i=0; i<limit-1; i++){
      double entry = iClose(Symbol(),PERIOD_CURRENT,i);
      
      BuyTP[i] = entry + atr[i]*tp_multiplier;
      SellTP[i] = entry - atr[i]*tp_multiplier;
      SellSL[i] = entry + atr[i]*sl_multiplier;
      BuySL[i] = entry - atr[i]*sl_multiplier;
   }
   
   return(rates_total);
}

