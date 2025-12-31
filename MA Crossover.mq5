#property copyright "Copyright 2025, DAC"
#property link      "ganiuibrahim3000@gmail.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots 2

#property indicator_label1 "Buy"
#property indicator_type1 DRAW_ARROW
#property indicator_width1 1
#property indicator_color1 clrGreen

#property indicator_label2 "Sell"
#property indicator_type2 DRAW_ARROW
#property indicator_width2 1
#property indicator_color2 clrRed

input int fast_ma_period = 50; // Fast MA Period
input ENUM_MA_METHOD fast_ma_method = MODE_EMA; // Fast MA Method
input ENUM_APPLIED_PRICE fast_ma_price = PRICE_CLOSE; // Fast MA Applied Price

input int slow_ma_period = 100; // Slow MA Period
input ENUM_MA_METHOD slow_ma_method = MODE_EMA; // Slow MA Method
input ENUM_APPLIED_PRICE slow_ma_price = PRICE_CLOSE; // Slow MA Applied Price

double BuyArrows[];
double SellArrows[];

int handle_fast_ma;
int handle_slow_ma;

int OnInit(){
   SetIndexBuffer(0, BuyArrows);
   SetIndexBuffer(1, SellArrows);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   
   ArraySetAsSeries(BuyArrows,true);
   ArraySetAsSeries(SellArrows,true);
   
   handle_fast_ma = iMA(Symbol(),PERIOD_CURRENT,fast_ma_period,0,fast_ma_method,fast_ma_price);
   handle_slow_ma = iMA(Symbol(),PERIOD_CURRENT,slow_ma_period,0,slow_ma_method,slow_ma_price);

   return(INIT_SUCCEEDED);
}

int OnCalculate(const int32_t rates_total, // number of bars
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
      ArrayInitialize(BuyArrows, 0);
      ArrayInitialize(SellArrows, 0);
   }
   
   int limit = rates_total - slow_ma_period-1;
   
   double fast[];
   double slow[];
   
   CopyBuffer(handle_fast_ma,0,0,limit,fast);
   CopyBuffer(handle_slow_ma,0,0,limit,slow);
   ArraySetAsSeries(fast,true);
   ArraySetAsSeries(slow,true);
   
   for(int i=1; i<limit; i++){
      if(fast[i-1]>slow[i-1] && fast[i]<slow[i]) BuyArrows[i] = slow[i];
      else if(fast[i-1]<slow[i-1] && fast[i]>slow[i]) SellArrows[i] = slow[i];
   }
   
   return(rates_total);
}

