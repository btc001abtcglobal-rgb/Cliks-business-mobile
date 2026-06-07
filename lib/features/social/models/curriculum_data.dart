// AUTO-GENERATED CURRICULUM DATA FILE. DO NOT EDIT MANUALLY.

class AcademyModel {
  final String id;
  final String title;
  final String subtitle;
  final String gradientStart;
  final String gradientEnd;
  final String iconName;
  final String tag;
  final String desc;
  final List<PhaseModel> phases;

  const AcademyModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.gradientStart,
    required this.gradientEnd,
    required this.iconName,
    required this.tag,
    required this.desc,
    required this.phases,
  });
}

class PhaseModel {
  final String name;
  final String iconName;
  final List<CurriculumModuleModel> modules;

  const PhaseModel({
    required this.name,
    required this.iconName,
    required this.modules,
  });
}

class CurriculumModuleModel {
  final String id;
  final String title;
  final String level;
  final String duration;
  final String topicTitle;
  final String topicContent;

  const CurriculumModuleModel({
    required this.id,
    required this.title,
    required this.level,
    required this.duration,
    required this.topicTitle,
    required this.topicContent,
  });
}

class CurriculumData {
  static const List<AcademyModel> academies = [
    AcademyModel(
      id: "trading",
      title: "Enterprise Trading Academy",
      subtitle: "Learn how to trade and invest in the stock market with confidence using simple, practical step-by-step guides.",
      gradientStart: "#064E3B",
      gradientEnd: "#1B6B3A",
      iconName: "LineChart",
      tag: "Stock Trading",
      desc: "A complete 25-lesson course to master reading stock charts, analyzing company financials, and learning easy trading strategies.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Foundation & Market Understanding",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "mod-1",
              title: "Module 1: Introduction to Financial Markets",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "The Ecosystem Structure",
              topicContent: """The financial market is a sophisticated infrastructure allowing capital to flow from savers/investors to businesses needing growth funds.

### 🏦 Market Participants Matrix

* **Retail Investors**: Individual traders/investors putting in personal savings.
* **HNI (High Net-worth Individuals)**: Individuals with massive deployable capital exceeding ₹2 Crores.
* **DIIs (Domestic Institutional Investors)**: Local mutual funds (e.g., SBI Mutual Fund), insurance firms (LIC), and pension schemes.
* **FIIs (Foreign Institutional Investors)**: Giant international hedge funds, endowments, and foreign banks investing in Indian assets. They provide massive liquidity.

### 🏛️ Key Regulators & Depositories

* **SEBI (Securities & Exchange Board of India)**: The absolute apex watchdog protecting retail investor safety and regulating integrity.
* **NSE vs. BSE**: The primary National Stock Exchange (high liquidity, tech-driven) and Bombay Stock Exchange (oldest in Asia, vast listings).
* **Demat Depositories**: **NSDL** and **CDSL**. They serve as digital bank accounts holding your acquired share assets digitally to eliminate paper fraud.""",
            ),
            CurriculumModuleModel(
              id: "mod-2",
              title: "Module 2: Marketplace Pillars & Order Mechanics",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Execution & Matching Engines",
              topicContent: """Trading requires telling the exchange matching engine exactly how to act. Using the wrong product type or order logic causes heavy slippage losses.

### 📥 Order Matching Protocols

* **Bid/Ask Spread**: The "Bid" is the highest price a buyer wants to pay; the "Ask" is the lowest price a seller accepts. The gap is the spread. Highly liquid stocks have tight 0.05 paisa spreads.
* **Liquidity**: How easily you can buy/sell large volumes without impacting price. Low liquidity causes high slippage (getting filled at terrible rates).
* **Settlement Cycle**: NSE/BSE use **T+1 cycles**—transactions on Day T deliver shares to your Demat by Day T+1.

### 🛠️ Understanding Order Configurations

1. **Market Order**: Buy/Sell instantly at whatever price is currently printing on screen.
2. **Limit Order**: Specifying an exact threshold price. Triggers *only* when matching conditions align.
3. **Stop Loss Order (SL)**: A protection trigger. Lies dormant until stock hits trigger price, then executes automatically.
4. **Product Codes**:
   * **CNC (Cash & Carry)**: Fully paid long-term investing. No leverage.
   * **MIS (Margin Intraday)**: Dynamic day-trading with 5x leverage. Positions auto-liquidated at 3:20 PM.""",
            ),
            CurriculumModuleModel(
              id: "mod-3",
              title: "Module 3: Platforms & Broker Infrastructure",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "The Modern Terminal Architecture",
              topicContent: """Brokers act as tech pipelines connecting you directly to NSE/BSE matching servers.

### 💻 Terminal Components

* **Market Depth (L2 Data)**: Shows the top 5 pending buy and sell orders waiting on exchange order books. Tells you immediate demand/supply levels.
* **Option Chain**: A comprehensive map charting every single strike price, call/put pricing, and open interest positions for a stock.
* **Margin Management**: The RMS (Risk Management System) run by brokers monitors user accounts in real-time. If your losses exceed your capital buffer, the automated RMS systematically triggers margin-calls and liquidates assets.
* **API Hooks**: Connect customized algorithms or external Excel sheets directly to terminal systems for automated execution.""",
            ),
            CurriculumModuleModel(
              id: "mod-4",
              title: "Module 4: Economic & Market Ecosystem",
              level: "Beginner",
              duration: "25 Mins",
              topicTitle: "Macroeconomic Drivers",
              topicContent: """No stock operates in a vacuum. Macro factors set by central banks dictate massive institutional money flow.

### 💰 Central Banking & Policy

* **Repo Rate**: Set by the RBI (Reserve Bank of India). High rates increase corporate borrowing costs, reducing corporate expansion and theoretically pulling down equity valuations.
* **Inflation (CPI)**: Persistent inflation erodes purchasing power, prompting RBI to Hike rates.
* **USD-INR Mechanics**: A weakening Rupee boosts export companies (IT/Pharma) but hurts heavily importing companies (Oil/Paints).
* **Crude Oil Correlation**: India imports over 80% of its oil needs. Rising crude prices damage corporate profitability across aviation, logistics, and paint industries.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Fundamental Investing Masterclass",
          iconName: "Gem",
          modules: [
            CurriculumModuleModel(
              id: "mod-5",
              title: "Module 5: Financial Statements Deep Dive",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Reading Corporate Accounts",
              topicContent: """To invest for the long-term, you must inspect if the actual corporate engine generates growing cash.

### 📊 The Three Fundamental Columns

1. **Profit & Loss (P&L)**: Tracks Revenues, Operating Margins (EBITDA), Depreciation, Taxes, and net PAT (Profit After Tax). If EBITDA margins expand, the business enjoys scaling efficiency.
2. **Balance Sheet**: Evaluates total assets against external borrowing debt and internal Shareholder Equity.
3. **Cash Flow Statement**: Reveals the absolute cash moving in/out. Crucially, look for **Operating Cash Flow (OCF)**. High PAT with zero OCF flags fraudulent credit sales.""",
            ),
            CurriculumModuleModel(
              id: "mod-6",
              title: "Module 6: Ratios & Valuation Models",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Mastering Mathematical Valuations",
              topicContent: """Ratios help distinguish between an expensive hype trap and a fundamentally undervalued powerhouse.

### 📐 Advanced Mathematical Metrics

1. **P/E Ratio**: Price-to-Earnings tells you multiple paid. Higher than 50 demands extraordinary growth backing it.
2. **PEG Ratio (P/E to Growth)**: A PEG below 1.0 generally identifies an undervalued growth stock.
3. **ROCE vs ROE**: **Return on Capital Employed** assesses total funding efficiency including debt. Excellent management teams deliver ROCE above 20% consistently.
4. **Discounted Cash Flow (DCF)**: Estimating the net present value of a business by projecting future free cash flows back to the present day using a discount rate.""",
            ),
            CurriculumModuleModel(
              id: "mod-7",
              title: "Module 7: Corporate Actions & Shareholder Events",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Events Impacting Share Capital",
              topicContent: """Major events executed by the corporate board fundamentally affect equity liquidity and share counts.

### 📢 The Complete Corporate Event List

* **Stock Splits**: Breaking high-value shares (e.g., ₹5000 to 10 shares of ₹500) to improve retail trade accessibility. Total valuation stays static.
* **Dividends & Yield**: Retained profits sent directly as cash. Dividend Yield measures cash returned relative to market price.
* **Promoter Pledging**: Highly critical warning sign! If founders pledge their personal stock as collateral for heavy corporate debt, they risk forced market liquidation during crashes. Avoid companies where pledging exceeds 25% of promoter shares.""",
            ),
            CurriculumModuleModel(
              id: "mod-8",
              title: "Module 8: Sector & Business Analysis",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Evaluating Cyclicality and Moats",
              topicContent: """Different sectors run on completely unique economic cycles and metrics.

### 🏢 Analyzing Major Indian Sectors

* **Banking (BFSI)**: Track **NPA** (Non-Performing Assets) and Net Interest Margins (NIM). Rising NPAs flag system danger.
* **Information Tech (IT)**: Heavily driven by USD strength and international US client budgets.
* **Defensive vs. Cyclical**: FMCG/Pharma remain steady in recessions (Defensive). Infrastructure, Auto, Steel boom or bust based on economy (Cyclicals).
* **The Economic Moat**: Competitive advantages like absolute brand power (Maggi/iPhone) or high customer switching costs that guard profits against competitors.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 Technical Analysis Mastery",
          iconName: "LineChart",
          modules: [
            CurriculumModuleModel(
              id: "mod-9",
              title: "Module 9: Chart Reading & Price Action",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Foundations of Pure Price Action",
              topicContent: """Price Action assumes that news, earnings, and fundamentals are automatically calculated into the current chart pattern instantly.

### 📈 Market Structure Mechanics

* **The 3 Market Cycles**:
  1. **Uptrend**: Printing a clear, stair-case sequence of Higher Highs (HH) and Higher Lows (HL).
  2. **Downtrend**: Lower Highs (LH) and Lower Lows (LL).
  3. **Sideways/Consolidation**: Equal Highs and Lows bound in a tight range.
* **Breakouts**: When a range boundary is pierced with sudden violence.
* **Multi-Timeframe Analysis (MTFA)**: Use higher timeframes (Weekly/Daily) to find the trend, and smaller timeframes (15 Min/5 Min) to execute entry precision.""",
            ),
            CurriculumModuleModel(
              id: "mod-10",
              title: "Module 10: Candlestick Psychology",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Decoding Mass Psychology",
              topicContent: """Candlesticks capture the visual battleground between bulls and bears in fixed time buckets.

### 🕯️ The Essential Candlestick Codex

* **Hammer/Pinbar**: A tiny body resting atop a very long lower wick. Indicates heavy panic selling occurred, but buyers fiercely rejected those prices to close near the high. Bullish reversal sign.
* **Shooting Star**: Long upper wick, small lower body. Buyers tried pushing higher but institutional sellers stepped in at the top. Bearish reversal sign.
* **Bullish Engulfing**: A large green candle fully consuming/wrapping the entire body of the previous red candle. Signifies sudden, absolute buyer dominance.""",
            ),
            CurriculumModuleModel(
              id: "mod-11",
              title: "Module 11: Support, Resistance & Structure",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Building the Chart Skeleton",
              topicContent: """S/R zones are historical reference price zones where institutions typically build buy or sell order reserves.

### 🧱 Principles of Key Levels

* **Static Levels**: Horizontal zones where price bounced historically multiple times.
* **The Polar Principle**: A major Resistance level once broken hard upward converts directly into a new Support zone on subsequent retests.
* **Supply & Demand Zones**: Broader boxes where institutional liquidity imbalances reside, triggering rapid price originations.
* **Trendline Validation**: Slanted lines connecting rising lows or falling highs. The 3rd touch point generally offers the highest statistical accuracy.""",
            ),
            CurriculumModuleModel(
              id: "mod-12",
              title: "Module 12: Indicators & Momentum Systems",
              level: "Intermediate",
              duration: "35 Mins",
              topicTitle: "Mathematical Trend Following",
              topicContent: """Indicators process past price to reveal invisible factors like momentum, velocity, and volatility.

### 🛠️ The Professional Toolkit

* **Moving Averages (EMA)**: The **20 EMA** guides intraday momentum. The **200 EMA** represents the institutional macro bias. If price stays above 200 EMA, only buy setups.
* **RSI (Relative Strength Index)**: Ranges 0-100. Overbought (>70) flags danger; Oversold (<30) signals potential panic bottom. Look for **Divergences** between RSI and price.
* **VWAP (Volume Weighted Avg Price)**: Crucial for intraday trading. Acts as the average buying benchmark for big institutions. Price below VWAP implies bearish bias.""",
            ),
            CurriculumModuleModel(
              id: "mod-13",
              title: "Module 13: Volume & Smart Money Concepts",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Following Institutional Tracks",
              topicContent: """Smart Money (institutions) cannot hide their footprint because their massive order sizes must print on Volume charts.

### 🔍 Decoding The Trace

* **Volume Confirmation**: A breakout above resistance without high volume is likely a retail trap. True breakouts MUST have massive, 2x average volume spikes.
* **Accumulation/Distribution**: Long, tight consolidations where institutions quietly buy huge blocks without spiking price, before orchestrating a markup phase.
* **Liquidity Grabs**: Sweeping stop losses sitting just below support lines to collect shares before firing the price in the opposite direction.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Derivatives & Advanced Instruments",
          iconName: "Layers",
          modules: [
            CurriculumModuleModel(
              id: "mod-14",
              title: "Module 14: Futures Trading",
              level: "Advanced",
              duration: "35 Mins",
              topicTitle: "Leveraged Obligations",
              topicContent: """Futures permit trading large underlying asset baskets using a fraction of the capital (Margin).

### 🔄 Futures Operational Mechanics

* **Leverage Mechanics**: An index future lot might be worth ₹10 Lakhs, but your margin requirement is only approx ₹1.5 Lakhs (15%).
* **MTM (Mark-to-Market)**: Daily profit or loss is settled electronically in cash every single day at 3:30 PM.
* **Hedging**: Institutional portfolio managers sell futures to safeguard multi-crore long portfolios from market crashes.""",
            ),
            CurriculumModuleModel(
              id: "mod-15",
              title: "Module 15: Options Foundations",
              level: "Advanced",
              duration: "40 Mins",
              topicTitle: "Understanding Basic Call & Put Rights",
              topicContent: """Unlike futures, options give rights to the buyer without absolute obligation.

### 📍 Concepts of Options Contracts

* **Call Option (CE)**: Buyer bets price will rise.
* **Put Option (PE)**: Buyer bets price will fall.
* **Premium Components**: Premium consists of **Intrinsic Value** (real-money value) + **Time Value** (decaying hope).
* **Moneyness Breakdown**:
  * **ITM (In The Money)**: Real value exists. Safe but expensive.
  * **ATM (At The Money)**: Strike exactly equal to spot.
  * **OTM (Out of The Money)**: Zero intrinsic value. Pure speculation. Mostly expire at ₹0.""",
            ),
            CurriculumModuleModel(
              id: "mod-16",
              title: "Module 16: Options Greeks & Volatility",
              level: "Advanced",
              duration: "45 Mins",
              topicTitle: "Mathematical Decay and Acceleration",
              topicContent: """The Greek metrics calculate exactly how an option premium shifts under changing volatility, price, and time.

### 🇬🇷 The Big Four Greeks

1. **Delta**: Rate of change. Call Option delta goes from 0 to +1. Put goes 0 to -1.
2. **Theta (Time Decay)**: The daily decay value. Options are melting ice-cubes. Every night you hold, Theta decays the value. Highly beneficial for option sellers.
3. **Vega**: Sensitivity to volatility changes. If India VIX rises, all premiums swell up.
4. **IV Crush**: When an event ends (earnings, elections), volatility collapses instantly, crushing option premium values even if price hasn't shifted.""",
            ),
            CurriculumModuleModel(
              id: "mod-17",
              title: "Module 17: Professional Options Strategies",
              level: "Advanced",
              duration: "40 Mins",
              topicTitle: "Building Structured Risk Spreads",
              topicContent: """Professional derivative players almost never buy single naked options. They use defined-risk spreads to control risk.

### 📑 Core Structural Strategies

* **Bull Call Spread**: Buying a lower-strike Call and selling a higher-strike Call to reduce cost and hedge theta decay. Max loss is tightly capped.
* **Iron Condor**: Selling both an OTM Call and an OTM Put while buying further OTM wings as protection. Reaps max profits in non-directional sideways ranges.
* **Covered Call**: Holding physical delivery of stocks and selling OTM Calls monthly to generate consistent cash rent.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Trading Styles & Strategy Design",
          iconName: "Briefcase",
          modules: [
            CurriculumModuleModel(
              id: "mod-18",
              title: "Module 18: Scalping & Intraday Trading",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Zero-Overnight Risk Systems",
              topicContent: """Intraday systems demand intense focus, fast setups, and liquid instruments.

### ⏱️ Intraday Trade Frameworks

* **Scalping**: Ultra-short durations (seconds to 2 minutes) on 1-minute charts using massive sizes. Catches micro breakouts using 9 EMA.
* **ORB (Opening Range Breakout)**: Evaluating the high and low boundaries of the first 15 minutes, and entering directionally when broken with heavy volume.
* **VWAP Bounce**: Buying support near the VWAP line when strong volume establishes an early institutional trend.""",
            ),
            CurriculumModuleModel(
              id: "mod-19",
              title: "Module 19: Swing Trading Systems",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Capturing Mid-Term Trend Swings",
              topicContent: """Holds positions for days to weeks. Requires 15-30 mins daily analysis, perfect for working professionals.

### 📈 Swing Concepts

* **Pullback Entries**: Letting a stock break out, waiting for a 30-40% drop back to its 50 EMA or broken resistance (Support), and buying the bounce.
* **Gap Trading**: Spotting morning earnings gaps and either trading in gap direction or fading them on overextension.""",
            ),
            CurriculumModuleModel(
              id: "mod-20",
              title: "Module 20: Positional & Long-Term Investing",
              level: "Beginner",
              duration: "25 Mins",
              topicTitle: "Compounding Wealth Structures",
              topicContent: """Positional systems focus on macroscopic economic shifts lasting months to multi-years.

### 💰 The Investor Core

* **Trend Following**: Entering powerful weekly chart breakouts and trailing the 20-Week EMA until a structural change.
* **SIP Methodology**: Consistent monthly purchases ignoring interim volatilities to benefit from Rupee Cost Averaging.
* **Portfolio Rebalancing**: Trimming asset allocations yearly to restore targeted risk boundaries.""",
            ),
            CurriculumModuleModel(
              id: "mod-21",
              title: "Module 21: Strategy Building & Backtesting",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Validating the Trading Edge",
              topicContent: """A trading strategy without written data validations is simply blind hope.

### 📋 Framework for Building

1. **Define The Set**: Write exact logical conditions for entry (e.g., Price > 200 EMA + Bullish engulfing at Support).
2. **The Backtest**: Manually scan the past 2 years of chart data and log every trade setup.
3. **Metric Target**: Your setup must achieve positive **Expectancy**. Expectancy = (Win% * Avg Win) - (Loss% * Avg Loss). Even a 40% win rate yields immense wealth if Avg Win is 2.5x Avg Loss.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 6 \u2014 Risk, Psychology & Performance",
          iconName: "ShieldAlert",
          modules: [
            CurriculumModuleModel(
              id: "mod-22",
              title: "Module 22: Risk Intelligence & Capital Protection",
              level: "Crucial",
              duration: "35 Mins",
              topicTitle: "Preventing Account Ruin",
              topicContent: """The ultimate secret of professional trading is preserving capital at all cost.

### 🛡️ Capital Survival Mathematics

* **The 1% Golden Rule**: Never risk more than 1% of total capital on any singular trade.
* **Position Sizing Formula**:
  * *Shares = (Capital * 0.01) ÷ (Entry Price - Stop Loss Price)*
  * *Example*: Capital ₹1,00,000 (Risk = ₹1,000). Entry ₹500, SL ₹480 (Risk/share = ₹20). Buying volume = 1000 / 20 = **50 Shares**.
* **Drawdown Recovery**: A 10% loss requires 11% to recover. A 50% loss requires an impossible 100% gain to break even. Never let losses compound.""",
            ),
            CurriculumModuleModel(
              id: "mod-23",
              title: "Module 23: Trading Psychology & Discipline",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Conquering Internal Biological Urges",
              topicContent: """The human brain is biologically hardwired to fail in trading. We run from pain (realizing losses) and seek instant safety (booking profits early).

### 🧠 Psychological Pitfalls

* **FOMO (Fear of Missing Out)**: Entering too late out of pure greed.
* **Revenge Trading**: Scaling size after a loss to "win it back."
* **Aversion to Loss**: Refusing to execute a Stop Loss, praying for a rebound until a minor 2% loss destroys the account. True professionals view Stop Losses as normal, calculated business expenses.""",
            ),
            CurriculumModuleModel(
              id: "mod-24",
              title: "Module 24: Professional Trading Operations",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Operating Trading as a Business",
              topicContent: """Retail traders act like gamblers; professionals establish standard operational workflows.

### 📋 Operational Checklist

* **Daily Journaling**: Record entry reason, chart snap, emotion at entry, slip value, and exit reasoning for every trade.
* **KPI Analytics**: Review your win rate, maximum consecutive losses, profit factor, and average hold times monthly.
* **Daily Routine**: 8:30 AM global market scans; 9:00 AM pre-market setups; 9:15 AM focus execution; 3:30 PM log performance and switch system off.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 7 \u2014 Indian Market Compliance & Growth",
          iconName: "Gavel",
          modules: [
            CurriculumModuleModel(
              id: "mod-25",
              title: "Module 25: Indian Taxes, Charges & Legal Compliance",
              level: "Crucial",
              duration: "40 Mins",
              topicTitle: "Taxes, Charges, and ITR Filing",
              topicContent: """Trading generates legal taxable income that must be filed under exact heads with the Indian Income Tax Department.

### 💸 Mandatory Transactional Fees

1. **Brokerage**: Direct fee paid to broker (delivery usually ₹0; intraday/F&O flat ₹20).
2. **STT (Securities Transaction Tax)**: Goverment levy on turnover value. High on equities (0.1% buy/sell).
3. **GST**: 18% on the combined total of Brokerage + Exchange charges.
4. **Stamp Duty / SEBI Fee**: Mandatory micro-fees applied per turnover crore.

### 📁 The Indian Income Tax Framework

* **Short-Term Capital Gains (STCG)**: Equity delivery held under 12 months. Flat tax rate of **20%**.
* **Long-Term Capital Gains (LTCG)**: Delivery held over 12 months. Taxed at **12.5%** on gains over ₹1.25 Lakhs.
* **Intraday Trading**: Deemed **Speculative Business Income**. Taxed at your slab.
* **F&O Trading**: Deemed **Non-Speculative Business Income**. Add to total income, tax at personal slab. You can deduct legitimate expenses like internet, computer, advisory fees, and broker charges against business revenues.""",
            ),
          ],
        ),
      ],
    ),
    AcademyModel(
      id: "sip",
      title: "SIP Wealth Builder",
      subtitle: "Grow your wealth automatically and consistently over time using disciplined investment plans.",
      gradientStart: "#1E3A8A",
      gradientEnd: "#3B82F6",
      iconName: "TrendingUp",
      tag: "SIP & Compounding",
      desc: "Discover how to set up systematic plans, automatically increase your savings monthly, and use compounding to reach your goals.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Compounding Dynamics & Fundamentals",
          iconName: "Target",
          modules: [
            CurriculumModuleModel(
              id: "sip-1",
              title: "Module 1: The Automated Compounding Engine",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "Harnessing Continuous Growth",
              topicContent: """A Systematic Investment Plan (SIP) is the primary automation vehicle for recurring retail capital growth.

### ⏳ The Real Value of Time

* **Time-Horizon Dominance**: Starting earlier with smaller capital outstrips larger, delayed capitals by massive mathematical factors.
* **Rupee Cost Averaging**: Eliminating market timing risk. High markets buy few units, low markets buy heavy units, creating excellent mean-weighted acquisition costs.
* **Dopamine Management**: Automated transfers remove the psychological anxiety of watching daily market fluctuations.""",
            ),
            CurriculumModuleModel(
              id: "sip-2",
              title: "Module 2: The Math Framework: Rule of 72, 114 & 144",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "Speed Calculations for Capital",
              topicContent: """Professional planning demands quick rules to understand compounding velocity.

### 📊 Critical Compound Math

* **Rule of 72**: Divide 72 by expected yield to find the years needed to **Double** your principal.
* **Rule of 114**: Calculate years to **Triple** your capital value.
* **Rule of 144**: Predicts the exact time horizon needed to **Quadruple** your wealth.""",
            ),
            CurriculumModuleModel(
              id: "sip-3",
              title: "Module 3: Designing Step-Up (Top-Up) SIP Architectures",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "Compound Accelerators",
              topicContent: """Standard SIPs are good, but dynamic Step-Ups supercharge freedom timelines.

### 🚀 Scaled Wealth Velocity

* **Income Parity**: Linearly scale monthly deposits annually by 10%-15% aligned with career increments.
* **Terminal Wealth Impact**: A ₹10k standard monthly SIP over 20 years yields ₹98 Lakhs. A 10% annual Step-Up yields over ₹2.05 Crores!
* **Zero Friction Integration**: Modern platforms allow scheduling automatic yearly percentage escalations.""",
            ),
            CurriculumModuleModel(
              id: "sip-4",
              title: "Module 4: Smart Flex & Pause Configurations",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Configurable Systematic Architectures",
              topicContent: """Dynamic financial states require adaptive engines to prevent compound breaking.

### ⚙️ Smart Overrides

* **The Pause Protocol**: Stop contributions for up to 3-6 months during temporary liquidity crunch, without stopping accumulated compounding units.
* **Dynamic Flexible Mode**: Automated scale-down during high business overhead seasons and automated scale-up during cash-flush seasons.""",
            ),
            CurriculumModuleModel(
              id: "sip-5",
              title: "Module 5: Trigger-Based & Value-Averaging VIPS",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Conditional Execution SIPs",
              topicContent: """VIPS (Value Investment Plans) apply logical triggers directly to systemic deployments.

### 🧠 Algorithmic Investing

* **Index Triggers**: E.g. Deploy additional 50% allocation if Nifty Corrections exceed 5% in 10 days.
* **Value Averaging**: Investing more when valuations (PE) are cheap, and cutting deployable size when market valuations swell.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Equity SIP Classifications",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "sip-6",
              title: "Module 6: Large-Cap SIP Bluechips",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Defensive Wealth Columns",
              topicContent: """Constructing the resilient foundation of the systematic portfolio.

### 🛡️ Large-Cap Core

* **Low Volatility**: Deploys in top 100 NSE companies. Lower corrections, high stability.
* **Mean Return Predictability**: Solid historical track records with consistent defensive dividends.""",
            ),
            CurriculumModuleModel(
              id: "sip-7",
              title: "Module 7: Mid-Cap Growth Multipliers",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Mid-Range Expansion Engines",
              topicContent: """Acquiring high potential market participants ranked 101-250.

### 📈 Growth Expansion

* **High Beta Yields**: Potential for superior alpha compared to large caps over a 7+ year cycle.
* **Higher Drawdowns**: Requires strict mental resilience during mid-cycle bear phases.""",
            ),
            CurriculumModuleModel(
              id: "sip-8",
              title: "Module 8: Small-Cap Alpha Outliers",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Explosive Wealth Growth",
              topicContent: """Navigating direct small enterprise capital deployments.

### 🌋 Highly Asymmetric Scaling

* **Multi-bagger Vectors**: Deploys from company 251st onward. Massive exponential returns potential.
* **Risk Mitigation**: Must be run only via long-term SIPs to average out sharp 40%+ corrections.""",
            ),
            CurriculumModuleModel(
              id: "sip-9",
              title: "Module 9: Flexi-Cap Agnostic SIPs",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Dynamic Market Adaptations",
              topicContent: """Leveraging adaptive fund managers across capitalization bands.

### 🔄 Agnostic Mandates

* **Capital Shift**: Automatic reallocation across Small, Mid, Large Caps by fund managers based on macro cycles.
* **Active Freedom**: Zero SEBI restrictive bounds on cap weightages.""",
            ),
            CurriculumModuleModel(
              id: "sip-10",
              title: "Module 10: Multi-Asset & Balanced Advantage (BAF)",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Systematic Diversification",
              topicContent: """Reducing portfolio correlation by pairing equity with debt and gold.

### ⚖️ Balanced Engines

* **Volatility Cushion**: Lowers standard deviation of your returns curve significantly.
* **Arbitrage Yield**: Utilizes derivative cash-futures spreads to deliver stable tax-efficient yields.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 Lifecycle Goal Architectures",
          iconName: "Briefcase",
          modules: [
            CurriculumModuleModel(
              id: "sip-11",
              title: "Module 11: Retirement Corpus Modeling",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Securing Financial Freedom",
              topicContent: """Structuring SIPs to replace active earned income permanently.

### 🏖️ Passive Exit Targets

* **Inflation Adjustment**: Factoring 6-7% annual inflation to ensure future buying power is protected.
* **Sustainment Index**: Aiming for 25x-30x annual expense corpus via dedicated, unbreakable monthly engines.""",
            ),
            CurriculumModuleModel(
              id: "sip-12",
              title: "Module 12: Child Education & Lifecycle Events",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Time-Framed Specific Objectives",
              topicContent: """Mapping dynamic target years to appropriate asset categories.

### 🎓 Educational Inflation

* **Higher Escalation**: Target education costs generally escalate at 10-12% annually.
* **Syllabus Strategy**: High Equity exposure in initial years, tapering into debt 3 years before collegiate events.""",
            ),
            CurriculumModuleModel(
              id: "sip-13",
              title: "Module 13: Tax Harvesting & The ELSS Lock-In",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Tax Efficiency Mechanisms",
              topicContent: """Leveraging Section 80C provisions via the short lock-in Equity Linked Savings Scheme.

### 💸 Tax Shield Alpha

* **Under Section 80C**: Secure deduction for up to ₹1.5 Lakhs of capital deployed per annum.
* **Shortest Tenure**: Possesses a mandatory 3-year lock-in, vastly superior to 15-year PPF or 5-year FDs.""",
            ),
            CurriculumModuleModel(
              id: "sip-14",
              title: "Module 14: Liquid Fund Emergency Buckets",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Short-Horizon Capital Reserves",
              topicContent: """Creating high liquidity, low risk reserves for unanticipated life events.

### 🚨 Emergency Guard

* **T-Bills & Call Money**: Investments in secure 91-day government/commercial debt papers.
* **Instant Liquidation**: Online redemption availability with payouts typically in under 24 hours.""",
            ),
            CurriculumModuleModel(
              id: "sip-15",
              title: "Module 15: International/US Equity Diversifiers",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Geographic Non-Correlation",
              topicContent: """Hedging local market systemic risks by acquiring global technology enterprises.

### 🗺️ Global Reach

* **Currency Hedge**: Captures US Dollar appreciation against local currency INR.
* **Monetary Decoupling**: Insulates a portion of your portfolio from local macro-economic events.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Ratios, Benchmarks & Costs",
          iconName: "LineChart",
          modules: [
            CurriculumModuleModel(
              id: "sip-16",
              title: "Module 16: Rolling Returns vs Point-to-Point",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Accurate Performance Auditing",
              topicContent: """Point-to-point returns are often deceptive. Advanced compounders rely on rolling analysis.

### 🌀 Rolling Metrics

* **True Consistency**: Inspecting 3, 5, or 7-year rolling cycles to view average expected yields across all market entries.
* **Outperformance Ratio**: Evaluating how consistently a fund exceeds its target index across cyclic time blocks.""",
            ),
            CurriculumModuleModel(
              id: "sip-17",
              title: "Module 17: Deciphering the TER (Expense Ratio)",
              level: "Advanced",
              duration: "20 Mins",
              topicTitle: "Minimizing Manager Friction",
              topicContent: """Understanding the significant long-term impact of daily asset management charges.

### 📉 Expense Friction

* **Compounded Drag**: An extra 1% in TER over 25 years can deplete up to 15-20% of the absolute final terminal corpus.
* **Direct Superiority**: Direct plans bypass distribution fees, granting 0.5% to 1.0% higher CAGR performance.""",
            ),
            CurriculumModuleModel(
              id: "sip-18",
              title: "Module 18: Evaluating Volatility: Standard Deviation & Beta",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Statistical Risk Quantification",
              topicContent: """Measuring fund variance to understand expected turbulence.

### 📐 Risk Ratios

* **Standard Deviation**: Measures absolute yield variation. Lower variation implies smoother returns.
* **Beta Index**: Measures fund volatility relative to its benchmark index. A beta of 0.8 is defensive; 1.2 is aggressive.""",
            ),
            CurriculumModuleModel(
              id: "sip-19",
              title: "Module 19: Reward Evaluation: Sharpe & Sortino Ratios",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Risk-Adjusted Yield Auditing",
              topicContent: """High yields mean nothing if the excessive risk is taken to generate them.

### ⚖️ Reward Ratios

* **Sharpe Ratio**: Calculates excess yield per unit of total deviation risk. Higher is infinitely superior.
* **Sortino Index**: Only penalizes negative downside deviations. Provides real-world protection measurement.""",
            ),
            CurriculumModuleModel(
              id: "sip-20",
              title: "Module 20: Tracking Active Fund Alpha",
              level: "Advanced",
              duration: "20 Mins",
              topicTitle: "Evaluating Portfolio Efficiency",
              topicContent: """Validating if active management cost generates proportional value.

### 🎯 The Alpha Check

* **Alpha Metrics**: Positive Alpha means fund manager outperformed direct passive index risk-return bounds.
* **When to Switch**: Underperformance for over 4-6 consecutive quarters against Benchmark and Category Avg.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Professional Exit & SWP Mastery",
          iconName: "ShieldAlert",
          modules: [
            CurriculumModuleModel(
              id: "sip-21",
              title: "Module 21: The SWP (Systematic Withdrawal Plan)",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Automated Income Engineering",
              topicContent: """Transitioning accumulated capital into highly tax-efficient monthly salaries.

### 💸 Income Inversion

* **Tax Arbitrage**: SWP withdrawals are taxed as capital gains, not personal income slab rates, creating vast tax alpha.
* **Rupee Cost Harvesting**: Systematically selling few units when market prices are high.""",
            ),
            CurriculumModuleModel(
              id: "sip-22",
              title: "Module 22: STP (Systematic Transfer Plans) Triggers",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Gradual Capital Transitions",
              topicContent: """Moving lump-sum funds into highly volatile equity gradually to optimize entry.

### 🔄 Transition Mechanics

* **Debt to Equity**: Depositing bulk capital into Liquid/Debt, and scheduling monthly automatic STPs into Equity.
* **De-risking Target**: Reversing STP to shift Equity to Debt 3 years before an established fixed life goal.""",
            ),
            CurriculumModuleModel(
              id: "sip-23",
              title: "Module 23: Inflation Erosion & Protection Scans",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Preserving True Purchasing Power",
              topicContent: """Evaluating the real rate of return after factoring persistent inflation.

### 🛡️ Value Guard

* **Real Returns**: Nominal yield minus annual CPI Inflation. Standard FDs yield negative real returns.
* **Equity Premium**: Historic capacity of diversified equities to deliver 5-6% real alpha above inflation.""",
            ),
            CurriculumModuleModel(
              id: "sip-24",
              title: "Module 24: Managing Systematic Portfolio Rebalancing",
              level: "Crucial",
              duration: "25 Mins",
              topicTitle: "Restoring Asset Weights",
              topicContent: """Regularizing equity/debt exposures to limit unintended portfolio drift.

### ⚖️ Drift Protection

* **Systematic Trim**: If dynamic bull markets balloon equity allocation from 60% to 75%, trim 15% back to Debt/Gold.
* **Yearly Cadence**: Conducting asset reviews annually or when drift exceeds 5% thresholds.""",
            ),
            CurriculumModuleModel(
              id: "sip-25",
              title: "Module 25: Tax Optimization & Long-Term Exits",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Statutory Exit Compliance",
              topicContent: """Exiting wealth structures with maximum legal tax minimization.

### 🏛️ Statutory Exit Shield

* **LTCG Cushion**: Up to ₹1.25 Lakhs of Long-Term capital gains are 100% tax-exempt annually.
* **Tax Harvesting**: Intentionally booking ₹1.25 Lakh gains annually and immediately reinvesting to step-up base cost.""",
            ),
          ],
        ),
      ],
    ),
    AcademyModel(
      id: "mutual_funds",
      title: "Mutual Funds Masterclass",
      subtitle: "Learn how to choose the best mutual funds to safely grow your money and beat inflation.",
      gradientStart: "#5B21B6",
      gradientEnd: "#8B5CF6",
      iconName: "PieChart",
      tag: "Mutual Funds",
      desc: "An easy-to-follow masterclass on picking top-performing funds, understanding index funds, and reducing investment fees.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Ecosystem & Industry Infrastructure",
          iconName: "Database",
          modules: [
            CurriculumModuleModel(
              id: "mf-1",
              title: "Module 1: AMC Structural Foundations",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Industry Custodian Mapping",
              topicContent: """Mutual funds are highly regulated conduits pooling public capital.

### 🏗️ Organizational Layers

* **AMC (Asset Management Company)**: The corporate entity designing and executing fund schemes.
* **Trustee Board**: The legal guardians safeguarding investor interest, verifying AMC policies.
* **Custodian (Banks)**: Third-party vaults physically holding client securities to eliminate internal theft.""",
            ),
            CurriculumModuleModel(
              id: "mf-2",
              title: "Module 2: Demystifying NAV & Pricing Mechanics",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Net Asset Value Computation",
              topicContent: """Decoding the underlying price per unit of a mutual scheme.

### 📐 Daily Valuations

* **Formula Math**: *(Current Market Value of Assets - Statutory Liabilities) / Units Outstanding*.
* **Cut-off Times**: Exact transaction times dictating whether you receive Today's NAV or Tomorrow's NAV.""",
            ),
            CurriculumModuleModel(
              id: "mf-3",
              title: "Module 3: Direct vs Regular Plan Economics",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Eliminating Middlemen Drag",
              topicContent: """Distinguishing between self-directed and agent-distributed fund architectures.

### ⚖️ Asset Yield Drag

* **Brokerage Commissions**: Regular plans charge up to 1% annual commission directly from your compounding capital.
* **Direct Platform Leverage**: Direct investments grant the exact same assets but compound at higher annual CAGRs.""",
            ),
            CurriculumModuleModel(
              id: "mf-4",
              title: "Module 4: AUM Scale & Liquidity Thresholds",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Sizing the Investment Vessel",
              topicContent: """Evaluating how massive Assets Under Management (AUM) impact fund agility.

### 📊 Scale Constraints

* **Large-Cap Scale**: Large AUM is highly beneficial, offering vast operational scaling.
* **Small-Cap Friction**: Enormous AUM in small-caps can limit the manager's ability to deploy capital efficiently.""",
            ),
            CurriculumModuleModel(
              id: "mf-5",
              title: "Module 5: Regulatory Bodies: SEBI & AMFI Roles",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Statutory Safety Frameworks",
              topicContent: """Understanding the oversight ensuring institutional reliability.

### 🏛️ Oversight Columns

* **SEBI**: Apex statutory regulator. Sets stringent category limits and absolute pricing transparency rules.
* **AMFI**: Industry trade body. Configures industry standard certifications and compliance.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Equity Category Deep Dive",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "mf-6",
              title: "Module 6: Large-Cap Pillars",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Top 100 Dominance",
              topicContent: """Stable mandates restricting capital to India's largest corporations.

### 🛡️ Bluechip Core

* **Mandatory Allocation**: Minimum 80% exposure into top 100 capitalized NSE enterprises.
* **Defensive Qualities**: Ideal for capital preservation with moderate upside exposure.""",
            ),
            CurriculumModuleModel(
              id: "mf-7",
              title: "Module 7: Mid-Cap Dynamics",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Mid-Cycle Growth Capture",
              topicContent: """Mandates focused on rapid scaling medium corporations.

### 📈 Expanding Frontiers

* **Position Mapping**: Minimum 65% allocation in ranks 101 to 250.
* **Cyclic Volatility**: Delivers explosive alpha during economic expansions, but sharp drawdowns.""",
            ),
            CurriculumModuleModel(
              id: "mf-8",
              title: "Module 8: Small-Cap Explosion",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Emerging Multibagger Vectors",
              topicContent: """High-risk mandates targeting corporations ranked 251st onwards.

### 🌋 High Asymmetry

* **Extreme Alpha**: Potential for multibagger returns via highly scaling small enterprises.
* **Exit Friction**: Fund managers must maintain higher liquidity buffers to handle potential heavy redemptions.""",
            ),
            CurriculumModuleModel(
              id: "mf-9",
              title: "Module 9: Multi-Cap vs Flexi-Cap Structuring",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Mandate Comparison Matrix",
              topicContent: """Decoding structural differences in diversified equity schemes.

### ⚖️ Structural Mandates

* **Multi-Cap**: Legally mandated 25% each in Large, Mid, and Small caps. Balanced risk spread.
* **Flexi-Cap**: Fund manager holds 100% discretion to move weights anywhere based on evaluations.""",
            ),
            CurriculumModuleModel(
              id: "mf-10",
              title: "Module 10: Value & Contra Styles",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Contrarian Asset Hunting",
              topicContent: """Acquiring fundamentally sound businesses facing temporary market neglect.

### 🕵️ Anti-Hype Investing

* **Margin of Safety**: Acquiring assets trading below intrinsic value benchmarks.
* **Underperformance Horizon**: Value investing demands immense patience as value realization cycles are long.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 Passives, Factors & ETFs",
          iconName: "Briefcase",
          modules: [
            CurriculumModuleModel(
              id: "mf-11",
              title: "Module 11: Passive Investing & The Index Advantage",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Duplicating Market Benchmarks",
              topicContent: """Passive funds remove human manager biases to duplicate market yields.

### 🧭 Passive Foundations

* **SPIVA Scorecards**: Statistics reveal most active managers fail to exceed Index returns over long cycles.
* **Low Friction**: Minimal expense ratios (0.1% to 0.2%) compared to Active management.""",
            ),
            CurriculumModuleModel(
              id: "mf-12",
              title: "Module 12: ETF Mechanics & Market Trading",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Exchange Traded Infrastructure",
              topicContent: """Index funds structured to trade live like individual equities.

### ⚡ Live Liquidity

* **Intraday Tradeability**: Buy and sell instantly on the NSE/BSE throughout the market session.
* **Authorized Participants**: Market makers creating units to ensure ETF price tracks Net Asset Value.""",
            ),
            CurriculumModuleModel(
              id: "mf-13",
              title: "Module 13: Deciphering Tracking Error",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Measuring Passive Imperfection",
              topicContent: """Auditing the efficiency of passive/index fund replications.

### 📐 Tracking Gaps

* **Tracking Error**: Measures standard deviation of difference between fund and index yields.
* **Tracking Difference**: Absolute yield underperformance largely due to statutory fund expenses.""",
            ),
            CurriculumModuleModel(
              id: "mf-14",
              title: "Module 14: Factor & Smart Beta Indices",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Rules-Based Alpha Passive",
              topicContent: """Indices configured on mathematical factor rules rather than capitalization.

### 🧠 Factor Protocols

* **Momentum Factor**: Index of top stocks showing highest price acceleration.
* **Low Volatility Factor**: Index picking highly stable, low-beta defensive corporations.""",
            ),
            CurriculumModuleModel(
              id: "mf-15",
              title: "Module 15: Sector & Thematic Pitfalls",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Concentrated Risk Domains",
              topicContent: """Highly volatile funds restricting investments to single distinct sectors.

### 🌋 Sector Focus

* **Cyclical Timing**: Sector funds (e.g., Pharma, Tech) demand precise entry/exit timing.
* **No Diversification**: Fails to offer standard mutual fund protections during sector downturns.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Debt, Arbitrage & Hybrids",
          iconName: "LineChart",
          modules: [
            CurriculumModuleModel(
              id: "mf-16",
              title: "Module 16: Liquid & Overnight Safety",
              level: "Advanced",
              duration: "20 Mins",
              topicTitle: "Short Horizon Capital Sentry",
              topicContent: """The safest and most liquid segments of the mutual fund environment.

### 🛡️ Cash Equivalents

* **Overnight Schemes**: Invest in secure debt maturing in a single business day. Lowest risk.
* **Liquid Funds**: Invest in papers maturing under 91 days. High safety parking reservoir.""",
            ),
            CurriculumModuleModel(
              id: "mf-17",
              title: "Module 17: Duration Risk & Gilt Funds",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Interest Rate Sensitivity",
              topicContent: """Evaluating debt assets that fluctuate wildly with Central Bank Repo Rates.

### 📈 Interest Cycles

* **Inverse Correlation**: When interest rates drop, existing long-term Gilt prices rise sharply.
* **Duration Metrics**: Measures how sensitive a debt portfolio's valuation is to rate shifts.""",
            ),
            CurriculumModuleModel(
              id: "mf-18",
              title: "Module 18: Credit Risk Mechanics",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Corporate Default Assessments",
              topicContent: """Analyzing funds lending money to low credit rated corporations for higher yields.

### ⚖️ Default Risk

* **Yield Seeking**: Acquiring corporate papers rated AA, A, or BBB to capture yield spreads.
* **Illiquidity Trap**: Low-grade papers can become impossible to liquidate during credit crises.""",
            ),
            CurriculumModuleModel(
              id: "mf-19",
              title: "Module 19: Balanced Advantage (BAF) Dynamic Shifts",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Automated Dynamic Rebalancing",
              topicContent: """Dynamic asset allocation funds utilizing internal Valuation Models.

### ⚖️ Valuation Cushion

* **Greed & Fear Logic**: Deploys heavily in Debt during equity peaks, and buys heavy Equity during crashes.
* **Risk Softening**: Smoothens the portfolio ride significantly for conservative retail participants.""",
            ),
            CurriculumModuleModel(
              id: "mf-20",
              title: "Module 20: Arbitrage Funds & Tax Play",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Risk-Free Yield Harnessing",
              topicContent: """Simultaneously buying equity and selling futures to lock in spreads.

### 🛡️ Arbitrage Shield

* **Market Neutral**: Completely protected against directional equity crashes.
* **Tax Alpha**: Treated legally as Equity taxation, offering vast yields above bank savings.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Advanced Portfolio Picking & Tax",
          iconName: "ShieldAlert",
          modules: [
            CurriculumModuleModel(
              id: "mf-21",
              title: "Module 21: Auditing Fund Management Quality",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Manager Continuity Scans",
              topicContent: """Ensuring the core human decision architect remains sound.

### 👨‍💼 Manager Auditing

* **Track Records**: Inspecting the manager's historical performance across different AMCs.
* **Skin In The Game**: Verifying if AMC executives invest their personal capital in the scheme.""",
            ),
            CurriculumModuleModel(
              id: "mf-22",
              title: "Module 22: Portfolio Turnover Ratio (PTR)",
              level: "Advanced",
              duration: "20 Mins",
              topicTitle: "Auditing Transaction Costs",
              topicContent: """Measuring how frequently the fund manager buys/sells underlying assets.

### 🔄 Turnover Drag

* **High PTR**: Indicates active churning/trading. Increases operational costs hidden from TER.
* **Low PTR**: Indicates conviction and buy-and-hold institutional management.""",
            ),
            CurriculumModuleModel(
              id: "mf-23",
              title: "Module 23: Advanced Concentration Limits",
              level: "Advanced",
              duration: "20 Mins",
              topicTitle: "Single Stock Exposure Risk",
              topicContent: """Evaluating how dependent a fund is on a tiny subset of holdings.

### 📊 Concentration Scans

* **Top 10 Weight**: Verifying percentage of assets locked in top 10 corporate stocks.
* **Over-concentration**: Avoids single enterprise defaults destroying portfolio values.""",
            ),
            CurriculumModuleModel(
              id: "mf-24",
              title: "Module 24: Equity Taxation Mastery (STCG/LTCG)",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Equity Statutory Slabs",
              topicContent: """Indian tax code compliance on realized mutual scheme gains.

### 🏛️ Equity Slabs

* **STCG (<12 months)**: Flat **20%** realized gain tax.
* **LTCG (>12 months)**: Taxed at **12.5%** on realized gains exceeding standard ₹1.25 Lakhs exempt buffer.""",
            ),
            CurriculumModuleModel(
              id: "mf-25",
              title: "Module 25: Debt Taxation & Corporate Rules",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Fixed Income Statutory Compliance",
              topicContent: """Navigating regulatory tax changes on debt-oriented assets.

### 💸 Debt Realization

* **Slab Inversion**: New rules dictate debt mutual realizations are added to personal taxable income.
* **Tax Shield Need**: Arbitrage schemes and Hybrid equity structures are now critical to reduce debt tax drag.""",
            ),
          ],
        ),
      ],
    ),
    AcademyModel(
      id: "more",
      title: "Alternative Assets & Debt",
      subtitle: "Explore safe ways to invest in gold, government bonds, and commercial property for steady income.",
      gradientStart: "#92400E",
      gradientEnd: "#D97706",
      iconName: "Gem",
      tag: "Gold & Safe Bonds",
      desc: "A professional guide to earning stable returns from secure government schemes, gold bonds, and rental real estate.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Sovereign Instruments & Safe Debt",
          iconName: "ShieldCheck",
          modules: [
            CurriculumModuleModel(
              id: "w-1",
              title: "Module 1: The Gold Standard & Sovereign Gold Bonds (SGB)",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Institutional Digital Gold",
              topicContent: """SGBs represent the ultimate sovereign wealth diversification instrument.

### 🏅 The SGB Supremacy

* **RBI Assurance**: Backed directly by the Government of India. Sovereign default risk is zero.
* **Dual Earning Channel**: Capture 100% of gold price appreciation plus a guaranteed **2.5% annual coupon interest**.
* **Tax Arbitrage**: Holding to the full 8-year maturity yields **100% Tax-Exempt** Long Term Capital Gains.""",
            ),
            CurriculumModuleModel(
              id: "w-2",
              title: "Module 2: Corporate Fixed Deposits (NBFC)",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Unsecured Corporate Income",
              topicContent: """Securing yield spreads above public banking rates via private placements.

### 🏢 Corporate Yields

* **Spread Premium**: Typically yields 1.5% to 2.5% above traditional state bank deposits.
* **Safety Filter**: Ensure you exclusively deploy in AAA or AA+ rated non-banking financial companies.""",
            ),
            CurriculumModuleModel(
              id: "w-3",
              title: "Module 3: Non-Convertible Debentures (NCD)",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Tradable Fixed Debt",
              topicContent: """Long-term corporate debt instruments registered on stock exchanges.

### 📊 Debt Listing

* **Coupon Payments**: Offers highly predictable monthly, quarterly, or annual cash flows.
* **Market Liquidity**: Listed NCDs can be traded prior to maturity on NSE/BSE secondary platforms.""",
            ),
            CurriculumModuleModel(
              id: "w-4",
              title: "Module 4: Government G-Secs & Treasury Bills",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Lending to the Sovereign",
              topicContent: """Directly financing Central Government capital requirements.

### 🏛️ National Paper

* **T-Bills**: Short term bills issued for 91, 182, or 364 day horizons. Issued at discounts.
* **G-Secs**: Long-horizon dated government bonds delivering semi-annual coupon cash.""",
            ),
            CurriculumModuleModel(
              id: "w-5",
              title: "Module 5: RBI Floating Rate Savings Bonds",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Dynamic Interest Rate Hedges",
              topicContent: """Safeguarding against inflationary shifts via floating coupon yields.

### ⚖️ Dynamic Coupons

* **NSC Benchmarks**: Yields are reset semi-annually, pegged at a fixed 0.35% premium above NSC rates.
* **Inflation Cover**: Coupons automatically scale up during broader economic rate-hiking cycles.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Real Estate & Yield Infrastructures",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "w-6",
              title: "Module 6: Real Estate Investment Trusts (REITs)",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Fractional Trophy Asset Ownership",
              topicContent: """REITs function as mutual funds for institutional-grade commercial real estate.

### 🏢 Grade-A Property

* **Dividend Mandate**: Legally forced to distribute minimum **90% of Net Distributable Cash Flows** back to holders.
* **Capital Appreciation**: Enjoys commercial property valuation escalations over time.""",
            ),
            CurriculumModuleModel(
              id: "w-7",
              title: "Module 7: Infrastructure Investment Trusts (InvITs)",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Owning National Infrastructure",
              topicContent: """Instruments pooling capital to operate revenue-producing toll roads and power grids.

### 🛣️ National Arteries

* **Predictable Flows**: Gains stable cash derived from statutory toll fees and regulated electricity transmissions.
* **High Yield Spreads**: Typically delivers higher yields compared to REITs to compensate for asset concession risks.""",
            ),
            CurriculumModuleModel(
              id: "w-8",
              title: "Module 8: Fractional Commercial Real Estate Platforms",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Tokenized Tech Parks",
              topicContent: """Direct crowd-sourced ownership of specific premium office buildings.

### 🏢 Tech Warehousing

* **Grade Asset Specificity**: Allows pick-and-choose fractional investing in single tenant corporate assets.
* **High Entry Barriers**: High typical entry minimums compared to publicly traded stock market REITs.""",
            ),
            CurriculumModuleModel(
              id: "w-9",
              title: "Module 9: Real Estate vs Equity Cycles",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Cyclical Diversification",
              topicContent: """Navigating long-duration real estate expansion and contraction phases.

### ⚖️ Cycle Drift

* **Macro Divergence**: Real estate cycles typically stretch 10-12 years, decoupled from shorter stock volatility.
* **Inflation Pass-through**: Commercial rent escalations are generally written to track wholesale inflation indexes.""",
            ),
            CurriculumModuleModel(
              id: "w-10",
              title: "Module 10: Liquidity Disconnects in Real Assets",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Evaluating Real Exit Frictions",
              topicContent: """Recognizing the exit time requirements when dealing with physical-adjacent assets.

### ⏳ Exit Friction

* **Direct Exit Deficit**: Hard property can take months or years to liquidate in a bear phase.
* **The REIT Override**: Listed REITs bypass this, allowing instantaneous liquidation via market exchanges.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 Hard Metal & Gold Structures",
          iconName: "Gem",
          modules: [
            CurriculumModuleModel(
              id: "w-11",
              title: "Module 11: The Safe Haven: Physical Gold Mechanics",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Primal Hard Assets",
              topicContent: """Direct physical bullion as a defense against fiat currency collapse.

### 🏅 Bullion Defense

* **Making Charges**: Physical jewelry carries 8-20% waste charges. Direct bars/coins are superior.
* **Storage Friction**: Demands secure storage vaults and insurance premiums to prevent loss.""",
            ),
            CurriculumModuleModel(
              id: "w-12",
              title: "Module 12: Digital Gold Ecosystem & Custodians",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Secured Micro-Savings",
              topicContent: """Mobile enabled digital custody of fractional physical gold.

### ⚡ Micro Gold

* **Fractional Access**: Buy gold starting from as low as ₹1.
* **Custodial Spreads**: Higher buy/sell price spreads compared to stock market gold ETFs.""",
            ),
            CurriculumModuleModel(
              id: "w-13",
              title: "Module 13: Gold ETFs & Stock Market Liquidity",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Exchange Gold Infrastructure",
              topicContent: """Securities representing physical 99.5% pure gold trading on the stock market.

### 📊 Gold Listing

* **Total Transparency**: Eliminates storage worries and purity concerns entirely.
* **Tight Spreads**: The most liquid, low-friction way to trade short term gold cycles.""",
            ),
            CurriculumModuleModel(
              id: "w-14",
              title: "Module 14: Gold Mutual Funds",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Systematic Gold Exposure",
              topicContent: """Mutual fund units investing in underlying Gold ETFs.

### ⏳ Gold Systematic

* **Demat Not Required**: Permits automated gold accumulation SIPs directly from savings accounts.
* **Compounded Asset**: Seamlessly accumulates gold wealth over long horizons.""",
            ),
            CurriculumModuleModel(
              id: "w-15",
              title: "Module 15: Silver ETFs & Industrial Metal Dynamics",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "High Beta Precious Metals",
              topicContent: """Navigating silver as both a precious safe-haven and vital industrial metal.

### ⛓️ Industrial Correlation

* **High Volatility**: Silver experiences sharper rallies and corrections compared to gold.
* **Solar/EV Needs**: Industrial fabrication demand creates deep cyclical valuation runs.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Modern Alt-Platforms & Debt",
          iconName: "Briefcase",
          modules: [
            CurriculumModuleModel(
              id: "w-16",
              title: "Module 16: Peer-to-Peer (P2P) Lending Systems",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Crowdsourced Personal Credit",
              topicContent: """Disintermediating banks to lend capital directly to diversified consumer pools.

### ⚡ Crowd Lending

* **High Yield**: Potential for 10%-12% annual yields via micro-loan pools.
* **Default Scans**: Strict credit diversification across hundreds of borrowers is mandatory to absorb inevitable defaults.""",
            ),
            CurriculumModuleModel(
              id: "w-17",
              title: "Module 17: Invoice Discounting Platforms",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Supply Chain Capital Optimization",
              topicContent: """Purchasing bluechip corporate invoices at discounts for short-term payouts.

### 🏢 Working Capital

* **Short Horizons**: Extremely short cycles ranging typically from 30 to 90 days.
* **Enterprise Security**: Repayment dependent on the credit rating of the large paying corporate.""",
            ),
            CurriculumModuleModel(
              id: "w-18",
              title: "Module 18: Lease Financing Platforms",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Asset-Backed Equipment Yields",
              topicContent: """Fractionally buying machinery/vehicles and leasing to companies for monthly rental income.

### ⚙️ Asset Backed

* **Physical Underlying**: If the company defaults, the hard machinery can be repossessed.
* **Taxation Slabs**: Payouts often contain a mix of principal refund and taxable rent income.""",
            ),
            CurriculumModuleModel(
              id: "w-19",
              title: "Module 19: Target Maturity Debt Funds (TMF)",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Passive Indexed Fixed Income",
              topicContent: """Passive debt funds holding sovereign/AAA assets until a fixed maturity date.

### ⏳ Maturity Locks

* **Duration Predictability**: Eliminates rate volatility if you hold the fund until its pre-defined target year.
* **High Credit Quality**: Exclusively deploys in central G-Secs, SDLs, and AAA PSUs.""",
            ),
            CurriculumModuleModel(
              id: "w-20",
              title: "Module 20: Venture Debt & High-Yield Structures",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Financing High-Growth Startups",
              topicContent: """Debt provided to VC-backed startups, pairing fixed interest with equity upside warrants.

### 🌋 Hybrid Risk

* **Interest + Equity**: Predictable cash yields plus warrants that capture massive startup equity valuation hits.
* **Startup Friction**: Risk of absolute loss if startup fails to secure subsequent funding rounds.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Portfolio Anti-Fragility & Rebalancing",
          iconName: "LineChart",
          modules: [
            CurriculumModuleModel(
              id: "w-21",
              title: "Module 21: The All-Weather Asset Framework",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Surviving All Macro Seasons",
              topicContent: """Designing a structurally diversified framework immune to singular economic collapses.

### ⚖️ Macro Seasons

* **The 4 Seasons**: Inflation, Deflation, Economic Growth, Economic Stagnation.
* **Asset Mapping**: Gold shields against inflation; Stocks capture growth; T-Bills shield deflation.""",
            ),
            CurriculumModuleModel(
              id: "w-22",
              title: "Module 22: Sovereign Credit Risk Evaluation",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Assessing National Safety",
              topicContent: """Understanding credit parameters set by global rating agencies (S&P, Moody's).

### 🏛️ Sovereign Balance

* **Fiscal Deficits**: Evaluating the national borrowing levels against Gross Domestic Product.
* **Forex Reserves**: Strong reserves safeguard central currency against global market contagion.""",
            ),
            CurriculumModuleModel(
              id: "w-23",
              title: "Module 23: Cross-Asset Rebalancing Protocols",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Portfolio Weight Audits",
              topicContent: """Tactical reallocation protocols deployed to restrict portfolio risk creep.

### 🔄 Asset Trim

* **Anti-Cyclic Action**: Trim winning assets that became overweight and buy depressed, undervalued asset classes.
* **Dynamic Thresholds**: Execute rebalancing when any asset class drifts past 10% of its targeted weight.""",
            ),
            CurriculumModuleModel(
              id: "w-24",
              title: "Module 24: Tax Management Across Alt-Buckets",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Complex Income Compliance",
              topicContent: """Navigating distinct tax laws applied to various non-traditional payouts.

### 🏛️ Alt Tax Compliance

* **P2P & Lease Tax**: Usually treated as Other Income taxed at your personal highest slab.
* **REIT Dividends**: Subject to intricate rules depending on SPV taxation structures.""",
            ),
            CurriculumModuleModel(
              id: "w-25",
              title: "Module 25: Deep Strategic Cash Management",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Preserving Buying Power Dry Powder",
              topicContent: """Maintaining strategic opportunistic liquidity ready to exploit generational market crashes.

### 🚨 Dry Powder

* **Capital Readiness**: Keeping 10%-15% allocation in Liquid Funds waiting purely for equity corrections.
* **Greed Protocol**: Deploying cash systematically when public panic peaks and stock valuations fall below historical averages.""",
            ),
          ],
        ),
      ],
    ),
    AcademyModel(
      id: "crypto",
      title: "Crypto & Web3 Essentials",
      subtitle: "Master the basics of blockchain, DeFi lending, and digital currencies with direct step-by-step modules.",
      gradientStart: "#4F46E5",
      gradientEnd: "#7C3AED",
      iconName: "Activity",
      tag: "Crypto & Web3",
      desc: "An actionable 25-lesson course explaining Smart Contracts, Decentralized Exchanges, and Indian crypto tax rules.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Blockchain & Digital Asset Foundations",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "cry-1",
              title: "Module 1: The Genesis of Cryptography & Decentralization",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Decoupling Money from Central Entities",
              topicContent: """Cryptocurrency represents the first time history allows digital value transfer without middlemen.

### 🌐 Core Architectural Shift

* **The Double-Spend Problem**: Digital files can usually be copied infinitely. Cryptocurrencies use decentralized consensus to ensure a coin cannot be spent twice.
* **Distributed Ledgers**: Ledger records are not stored on one corporate server; they are duplicated across thousands of independent validator nodes globally.
* **Peer-to-Peer (P2P)**: Transactions happen directly between user wallets, cutting out clearing houses and clearing banks.""",
            ),
            CurriculumModuleModel(
              id: "cry-2",
              title: "Module 2: Inside the Blockchain: Blocks, Nodes, & Hashes",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Understanding Distributed Chains",
              topicContent: """A blockchain is literally a dynamic chain of data blocks linked securely using advanced cryptography.

### ⛓️ Block Validation Lifecycle

* **Mempool (Memory Pool)**: The digital waiting room where transactions sit after broadcast before being grouped into blocks.
* **Block Time**: The fixed cadence (e.g., Ethereum's 12 seconds) at which a new batch of transactions gets verified and appended.
* **Immutability**: Once a block is hashed and verified, altering it requires re-calculating the math for all subsequent blocks—making fraud computationally impossible.""",
            ),
            CurriculumModuleModel(
              id: "cry-3",
              title: "Module 3: Smart Contracts & Ethereum Virtual Machines",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Programmable Capital Protocols",
              topicContent: """While first-gen chains track static coins, Ethereum introduced active programming logic directly onto the ledger.

### 🧠 Smart Contract Logic

* **Deterministic If/Then**: "If Client deposits ₹X, then release collateral instantly." No human lawyers, no delays.
* **EVM (Ethereum Virtual Machine)**: A global, decentralized supercomputer running bytecode programs across all nodes in parallel.
* **Gas Fees**: The processing fee paid in ETH to network validators to execute computational steps.""",
            ),
            CurriculumModuleModel(
              id: "cry-4",
              title: "Module 4: Consensus Engines: Proof of Work vs. Stake",
              level: "Beginner",
              duration: "25 Mins",
              topicTitle: "How Decentralized Networks Agree",
              topicContent: """For a network to maintain one ledger, thousands of distinct computers must agree on block ordering.

### ⚖️ The Two Primary Engines

* **Proof of Work (PoW)**: High-power miners solve cryptographic puzzles. Offers supreme censorship resistance but consumes high electric energy.
* **Proof of Stake (PoS)**: Validators lock (stake) native tokens as security collateral to earn validation rights. Energy-efficient and highly scalable.""",
            ),
            CurriculumModuleModel(
              id: "cry-5",
              title: "Module 5: The Altcoin Universe: L1s, L2s, & DApps",
              level: "Beginner",
              duration: "25 Mins",
              topicTitle: "Mapping the Ecosystem Layers",
              topicContent: """The landscape consists of specialized layers designed to scale processing speed while keeping fees low.

### 🛸 Ecosystem Topology

* **Layer 1 (L1)**: Base settlement blockchains (e.g., Ethereum, Solana, Avalanche).
* **Layer 2 (L2)**: Execution frameworks (e.g., Arbitrum, Polygon) that process transactions off-chain, grouping them to post on L1 for cheap fees.
* **DApps**: Decentralized Applications that replace centralized services (socials, gaming, finance) via smart contract backends.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Decentralized Finance (DeFi) Ecosystem",
          iconName: "Zap",
          modules: [
            CurriculumModuleModel(
              id: "cry-6",
              title: "Module 6: Introduction to DeFi Architecture",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "The Open Finance Legos",
              topicContent: """DeFi replaces traditional financial intermediaries like brokers and banks with software code.

### 🏦 Core DeFi Values

* **Permissionless Access**: Anyone with an internet connection can trade, lend, or borrow; no credit scores or background verification checks.
* **Composable Systems**: "Money Legos" allows different platforms to plug directly into each other, enabling automated capital routing.""",
            ),
            CurriculumModuleModel(
              id: "cry-7",
              title: "Module 7: Decentralized Exchanges & Automated Market Makers",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Trading Without Central Orderbooks",
              topicContent: """DEXs use automated math equations to set prices instead of matching buyers and sellers manually.

### 🔄 AMM Dynamics

* **Liquidity Pools**: Smart contracts holding pairs of tokens (e.g., ETH/USDC) where traders trade against the pool.
* **Slippage**: The difference between the expected price and the final executed price due to changes in pool ratios.
* **Impermanent Loss**: The temporary loss liquidity providers suffer when relative token prices shift versus just holding tokens.""",
            ),
            CurriculumModuleModel(
              id: "cry-8",
              title: "Module 8: Decentralized Lending, Borrowing & Collateral",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Earning Yield & Accessing Liquid Cash",
              topicContent: """DeFi lending protocols allow users to deposit crypto to earn interest, or borrow against it instantly.

### 🛡️ Lending Protections

* **Over-Collateralization**: To borrow ₹100 of crypto, you must deposit ₹150 of collateral to shield the protocol from volatile drops.
* **Liquidation Engines**: If your collateral value drops below a set threshold, algorithms automatically auction your deposit to repay the loan.""",
            ),
            CurriculumModuleModel(
              id: "cry-9",
              title: "Module 9: Stablecoins: Fiat-Backed, Crypto-Backed & Algorithmic",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Bridging High Volatility to Stability",
              topicContent: """Stablecoins eliminate price volatility by pegging their market price 1:1 with assets like the US Dollar.

### 💵 The Stablecoin Taxonomy

* **Fiat-Backed**: Regulated tokens backed by hard USD in cash banks (USDC, USDT).
* **Crypto-Backed**: Backed by decentralized tokens like ETH in over-collateralized smart contracts (DAI).
* **Algorithmic**: Pegged purely using smart contract mint-and-burn loops without hard backing (High risk).""",
            ),
            CurriculumModuleModel(
              id: "cry-10",
              title: "Module 10: Yield Farming & Liquid Staking Mechanics",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Optimizing Capital Efficiency",
              topicContent: """Liquidity providers can deploy their capital across yield curves to compound interest rates.

### 🚜 Yield Optimization

* **Yield Farming**: Moving liquidity between protocols to capture the highest APY and reward incentives.
* **Liquid Staking (LSD)**: Staking native assets to secure the network while receiving a tradeable wrapper token (e.g., stETH) to use concurrently.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 NFTs, Web3 Governance & Asset Classes",
          iconName: "Gem",
          modules: [
            CurriculumModuleModel(
              id: "cry-11",
              title: "Module 11: Digital Ownership & Non-Fungible Tokens (NFTs)",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Authenticity and Digital Scarcity",
              topicContent: """NFTs utilize specific token standards to register unique ownership of non-interchangeable digital assets.

### 🎨 Beyond Digital Art

* **Token Standards**: Unlike fungible ERC-20 tokens, ERC-721 ensures every individual token ID is distinct.
* **Utility Cases**: Real-world tokenized property deeds, digital event ticketing, verifiable credentials, and gaming identity skins.""",
            ),
            CurriculumModuleModel(
              id: "cry-12",
              title: "Module 12: DAOs & Decentralized Corporate Governance",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "The Future of Group Coordination",
              topicContent: """Decentralized Autonomous Organizations represent a internet-native form of corporate organization.

### 🏛️ Distributed Management

* **Governance Tokens**: Holding tokens gives rights to vote on project roadmaps, treasury deployments, and protocol changes.
* **Treasury Wallets**: Funds are locked in multisig contracts and can only move if the community votes to approve proposals.""",
            ),
            CurriculumModuleModel(
              id: "cry-13",
              title: "Module 13: Web3 Identities, ENS & Interoperability",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Identity Sovereignty on Web3",
              topicContent: """Web3 allows users to log into applications using a self-custodial wallet instead of Facebook/Google accounts.

### 🔑 Secure Identity

* **ENS (Ethereum Name Service)**: Converting raw addresses (0x71C...) into readable domain names (yourname.eth).
* **Cross-Chain Bridges**: Software pipelines allowing tokens to move across distinct, unconnected blockchains.""",
            ),
            CurriculumModuleModel(
              id: "cry-14",
              title: "Module 14: Oracles & Bridging Real-World Data",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Connecting Off-Chain Data Feeds",
              topicContent: """Smart contracts cannot natively fetch external internet data (e.g., today's stock prices or weather).

### 📡 The Oracle Bridge

* **Decentralized Oracles**: Systems like Chainlink aggregate price feeds from multiple sources to inject reliable data into smart contracts.
* **Real-World Assets (RWA)**: Bringing traditional assets like US Treasuries, real estate, and gold directly on-chain.""",
            ),
            CurriculumModuleModel(
              id: "cry-15",
              title: "Module 15: GameFi, Play-to-Earn & The Metaverse",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "In-Game Asset Sovereignty",
              topicContent: """Blockchain gaming transfers asset ownership from centralized developers directly to the players.

### 🎮 GameFi Economies

* **Asset Ownership**: Players can trade game weapons, lands, and characters on open markets for real value.
* **Metaverse Spaces**: Interconnected virtual realities built with decentralized ownership of land packets.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Crypto Trading, Investing & Security",
          iconName: "LineChart",
          modules: [
            CurriculumModuleModel(
              id: "cry-16",
              title: "Module 16: Evaluating Crypto Fundamentals & Tokenomics",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Distinguishing Value from Hype",
              topicContent: """Crypto valuation requires auditing underlying coin economic models and supply schedules.

### 📈 Valuation Frameworks

* **FDV (Fully Diluted Valuation)**: Total value of the project once all restricted and locked tokens are in circulation.
* **Inflation Schedules**: Reviewing token emission rates and team unlocking cliffs that cause massive supply dumps.""",
            ),
            CurriculumModuleModel(
              id: "cry-17",
              title: "Module 17: Centralized Exchanges (CEX) vs. Wallet Self-Custody",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Where Your Digital Wealth Lives",
              topicContent: """Understanding the difference between storing assets with custodians and holding private keys personally.

### 🔑 Security Paradigm

* **Not Your Keys, Not Your Coins**: Storing on CEXs exposes you to exchange bankruptcy or freeze risks.
* **Custodial vs Non-Custodial**: Self-custody wallets (e.g. Metamask, Ledger) give you total exclusive ownership control.""",
            ),
            CurriculumModuleModel(
              id: "cry-18",
              title: "Module 18: Cold Wallets, Seed Phrases & Advanced Custody",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Fortifying High-Value Asset Vaults",
              topicContent: """Securing multi-generational wealth requires air-gapped, hardware storage systems.

### 🔒 Cold Storage Protocols

* **Hardware Wallets**: Dedicated devices that store private keys completely offline, signing transactions without exposing keys to the internet.
* **Seed Phrase Discipline**: The 12/24-word backup phrase must NEVER be typed into any digital file, screenshot, or cloud server.""",
            ),
            CurriculumModuleModel(
              id: "cry-19",
              title: "Module 19: On-Chain Analysis & Whale Tracking",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Reading the Transparent Ledger",
              topicContent: """Because public blockchains are fully transparent, you can trace large investor (whale) wallet balances.

### 🐳 Ledger Tracing

* **Exchange Inflows/Outflows**: High inflows to exchanges signal potential whale selling intent; outflows to cold wallets signify accumulation.
* **Active Addresses**: A healthy metric signaling real daily adoption growth.""",
            ),
            CurriculumModuleModel(
              id: "cry-20",
              title: "Module 20: Smart Contract Risk, Rug Pulls & Scam Prevention",
              level: "Advanced",
              duration: "35 Mins",
              topicTitle: "Surviving The Wild Cyber Frontier",
              topicContent: """Without banking safeguards, users are solely responsible for identifying exploits and scams.

### 🚨 Top Exploits to Sidestep

* **Rug Pulls**: Developers creating hype, selling out liquidity, and abandoning the project instantly.
* **Phishing Approvals**: Signing a malicious "SetApprovalForAll" transaction that allows hackers to drain your wallet assets.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Regulation, Taxes & Strategy",
          iconName: "Gavel",
          modules: [
            CurriculumModuleModel(
              id: "cry-21",
              title: "Module 21: Global Crypto Regulations & SEC Classifications",
              level: "Crucial",
              duration: "25 Mins",
              topicTitle: "Navigating the Legal Shift",
              topicContent: """Governments are defining whether cryptocurrencies are commodities, securities, or specialized digital assets.

### ⚖️ Legal Landscapes

* **The Howey Test**: A US legal standard used to assess if a digital token qualifies as an investment contract (Security).
* **MiCA (Markets in Crypto-Assets)**: Comprehensive framework by the European Union regulating stablecoin issuers and exchanges.""",
            ),
            CurriculumModuleModel(
              id: "cry-22",
              title: "Module 22: Indian Crypto Tax Framework (30% Flat + 1% TDS)",
              level: "Crucial",
              duration: "35 Mins",
              topicTitle: "Complying with the IT Act Section 115BBH",
              topicContent: """India treats crypto as "Virtual Digital Assets" (VDA) with very specific, strict tax mandates.

### 🇮🇳 Indian Tax Metrics

* **30% Flat Tax**: Flat tax on all net VDA transfer profits, without basic exemptions or slab benefits.
* **Zero Loss Offsetting**: Losses in Token A cannot be offset against gains in Token B; each transaction is taxed individually.
* **1% TDS**: Levied on the seller's overall transaction value to track the movement of capital.""",
            ),
            CurriculumModuleModel(
              id: "cry-23",
              title: "Module 23: Crypto Accounting & Tax Filing Tools",
              level: "Crucial",
              duration: "25 Mins",
              topicTitle: "Automating Heavy On-Chain Ledger Accounting",
              topicContent: """Manually calculating gains for hundreds of on-chain trades, swaps, and stakings is virtually impossible.

### 🖥️ Automated Portfolios

* **Tax Tools**: Software integrations (Koinly, CoinTracker) that sync with wallets and exchanges via APIs to generate tax-ready forms.
* **FIFO Ledger**: Moving through inventory using First-In, First-Out principles to determine exact token cost basis.""",
            ),
            CurriculumModuleModel(
              id: "cry-24",
              title: "Module 24: Structuring an Asymmetric Crypto Portfolio",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Positioning Volatile High-Upside Assets",
              topicContent: """Crypto asset allocation should be managed based on your overall capital tolerance thresholds.

### 📐 Smart Allocations

* **The Barbell Strategy**: Keeping 90% of capital in safe assets, and deploying 5%-10% into ultra high-growth crypto outliers.
* **Portfolio Splitting**: Anchoring the crypto side with Bluechips (BTC/ETH) and allocating smaller slices to higher-risk L2s or DeFi.""",
            ),
            CurriculumModuleModel(
              id: "cry-25",
              title: "Module 25: The Next Decade: CBDCs, AI Integration & Beyond",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Visualizing the Financial Future",
              topicContent: """Analyzing the converging intersections of digital money, AI processing, and sovereign digital ledger tools.

### 🚀 The Future Horizon

* **CBDCs (Central Bank Digital Currencies)**: Government digital fiat (e.g., Digital Rupee) which offers efficiency but brings privacy concerns.
* **AI + Blockchain**: Smart contracts running decentralized machine learning queries and managing machine-to-machine payment infrastructure.""",
            ),
          ],
        ),
      ],
    ),
    AcademyModel(
      id: "bitcoin",
      title: "Bitcoin Masterclass",
      subtitle: "A foundational guide to Bitcoin security, self-custody, and macroeconomics for long-term capital.",
      gradientStart: "#D97706",
      gradientEnd: "#EA580C",
      iconName: "BitcoinIcon",
      tag: "Bitcoin Hard Money",
      desc: "A professional 25-lesson curriculum detailing Bitcoin Mining, the 21M Hard Cap, and cold storage wallets.",
      phases: [
        PhaseModel(
          name: "Phase 1 \u2014 Genesis & The Philosophy of Money",
          iconName: "Compass",
          modules: [
            CurriculumModuleModel(
              id: "btc-1",
              title: "Module 1: The History of Fiat & The Fiat Standard",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Unveiling Currency debasement",
              topicContent: """To appreciate Bitcoin, you must first analyze the system it was designed to opt out from.

### 📜 Debt-Backed Money

* **The End of Bretton Woods (1971)**: When global currencies severed all ties to physical gold, allowing infinite money printing by central banks.
* **Inflation as a Hidden Tax**: Expansions in money supply directly erode the purchasing power of saved cash earnings over time.""",
            ),
            CurriculumModuleModel(
              id: "btc-2",
              title: "Module 2: Sound Money & The Hardness Metric",
              level: "Beginner",
              duration: "15 Mins",
              topicTitle: "The Physics of Real Money",
              topicContent: """Money is a tool to store time and energy. The "hardness" of money dictates its long-term reliability.

### 🧱 Stock-to-Flow Concept

* **Hard Money**: An asset where production costs are high and existing supply cannot be inflated by centralized command.
* **Stock-to-Flow Index**: Dividing existing supply by yearly new production. Bitcoin is mathematically hard-coded to possess the highest hardness ratio in human history.""",
            ),
            CurriculumModuleModel(
              id: "btc-3",
              title: "Module 3: Satoshi Nakamoto & The Cypherpunk Legacy",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Privacy, Cryptography & Releasing the Code",
              topicContent: """Bitcoin was not born in a vacuum; it was the culmination of decades of digital cash research.

### 🕶️ Cypherpunk Principles

* **The Whitepaper (Oct 31, 2008)**: Entitled "Bitcoin: A Peer-to-Peer Electronic Cash System".
* **No Single Point of Failure**: By remaining completely anonymous and stepping away, Satoshi guaranteed Bitcoin could never be subpoenaed or controlled.""",
            ),
            CurriculumModuleModel(
              id: "btc-4",
              title: "Module 4: The Anatomy of the Bitcoin Network",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Distributed Peer-to-Peer Consensus",
              topicContent: """Bitcoin is an open network running a software protocol that any computer on earth can run.

### 🖥️ Nodes vs. Miners

* **Nodes**: Keep the record. They act as the judiciary, verifying that miners follow the strict consensus rules.
* **Miners**: Propose new blocks. They expend physical energy to process transactions into the chain.""",
            ),
            CurriculumModuleModel(
              id: "btc-5",
              title: "Module 5: The Absolute 21 Million Hard Cap",
              level: "Beginner",
              duration: "20 Mins",
              topicTitle: "Programmed Scarcity in an Infinite Universe",
              topicContent: """For the first time, humanity has an asset with absolute, unalterable mathematical scarcity.

### 📊 Hard-Coded Economics

* **Fixed Supply**: The code strictly guarantees only 21,000,000 Bitcoins will EVER exist.
* **Divisibility**: Each Bitcoin is divisible into 100 Million sub-units called **Satoshis** (Sats).""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 2 \u2014 Mechanics, Hashes & The Protocol",
          iconName: "Layers",
          modules: [
            CurriculumModuleModel(
              id: "btc-6",
              title: "Module 6: Cryptographic Hashes & SHA-256 Protocol",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "The Mathematics of Bitcoin Security",
              topicContent: """Bitcoin uses the SHA-256 cryptographic hashing algorithm designed by the NSA.

### 🔐 Secure One-Way Math

* **One-Way Property**: Easy to generate a hash from input data, but impossible to reverse-engineer original data from the hash.
* **Collision Resistance**: Finding two inputs that yield the identical hash is mathematically impossible with modern computing power.""",
            ),
            CurriculumModuleModel(
              id: "btc-7",
              title: "Module 7: Public & Private Keys: Elliptic Curve",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Digital Signatures and True Asset Control",
              topicContent: """Your Bitcoin is secured using Elliptic Curve Cryptography (ECDSA) to create keys.

### 🔑 The Key Matrix

* **Private Key**: Your secret digital signature. Whoever controls the private key controls the capital.
* **Public Key / Address**: Generated from the private key. Safe to share publicly to receive transactions.""",
            ),
            CurriculumModuleModel(
              id: "btc-8",
              title: "Module 8: The UTXO Accounting Framework",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Understanding Unspent Output Models",
              topicContent: """Unlike banks that use simple "account balance" tables, Bitcoin tracks individual piles of coins.

### 💰 UTXO Dynamics

* **UTXO (Unspent Transaction Output)**: Think of them as physical bills in a wallet.
* **Transaction Inputs**: Spending Bitcoin combines existing UTXOs, signs them, and generates brand new UTXOs to the recipient and yourself (change).""",
            ),
            CurriculumModuleModel(
              id: "btc-9",
              title: "Module 9: Timechain, Mempools & Block Building",
              level: "Intermediate",
              duration: "20 Mins",
              topicTitle: "Ordering Time in a Decentralized World",
              topicContent: """Bitcoin solves the double spend problem by ordering transactions into specific block buckets.

### ⏳ Ledger Assembly

* **Block Space**: Space inside a Bitcoin block is scarce (approx 1-2MB).
* **Fee Market**: Miners naturally select transactions offering higher fees per byte from the mempool.""",
            ),
            CurriculumModuleModel(
              id: "btc-10",
              title: "Module 10: Soft Forks, Hard Forks & SegWit History",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Upgrading an Un-governed Protocol",
              topicContent: """Since nobody owns Bitcoin, upgrades must occur through community consensus.

### 🔄 Protocol Updates

* **Soft Fork**: A backwards-compatible upgrade where old nodes still accept new blocks.
* **Hard Fork**: An incompatible split resulting in two distinct blockchains (e.g., the Bitcoin Cash split of 2017).""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 3 \u2014 Mining, Energy & Security",
          iconName: "ShieldCheck",
          modules: [
            CurriculumModuleModel(
              id: "btc-11",
              title: "Module 11: Mining ASICs & Thermodynamic Security",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Anchoring Code to Physical Reality",
              topicContent: """Bitcoin uses thermodynamics to lock digital transactions, converting electricity directly into network protection.

### ⚙️ Mining Compute

* **ASIC**: Specialized hardware chips engineered to do only one thing—calculate SHA-256 hashes incredibly fast.
* **Hashrate**: The combined computational power actively securing the network.""",
            ),
            CurriculumModuleModel(
              id: "btc-12",
              title: "Module 12: The Automated Difficulty Adjustment",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Bitcoin's Central Nervous Regulator",
              topicContent: """Perhaps Satoshi's most brilliant innovation, the Difficulty Adjustment maintains the 10-minute pace automatically.

### ⚙️ Self-Regulation

* **2,016 Blocks cadence**: Every two weeks, the network measures miner speeds.
* **Dynamic Tuning**: If mining power increases, math problems become harder automatically; if miners leave, problems become easier.""",
            ),
            CurriculumModuleModel(
              id: "btc-13",
              title: "Module 13: The Bitcoin Halving Protocol",
              level: "Intermediate",
              duration: "30 Mins",
              topicTitle: "Visualizing the Supply Shock Cycles",
              topicContent: """Every 210,000 blocks (roughly 4 years), the new Bitcoin entering circulation is cut in half.

### ✂️ Supply Halvings

* **2009-2012**: 50 BTC per block.
* **Halving Mechanics**: Iteratively dropping rewards to 25, then 12.5, then 6.25, and 3.125 BTC per block, until terminal year 2140.""",
            ),
            CurriculumModuleModel(
              id: "btc-14",
              title: "Module 14: The 51% Attack & Network Anti-Fragility",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Understanding Network Defense Limits",
              topicContent: """What does it take to break or hack the Bitcoin global blockchain?

### 🛡️ Attack Costs

* **51% Attack**: Gaining more hashing power than the rest of the network combined.
* **Game Theory Defense**: At Bitcoin's current scale, acquiring the hardware/energy costs billions, and attacking the network would immediately crash the attacker's acquired asset value.""",
            ),
            CurriculumModuleModel(
              id: "btc-15",
              title: "Module 15: Mining & Environmental Realities",
              level: "Intermediate",
              duration: "25 Mins",
              topicTitle: "Debunking the Energy Narrative",
              topicContent: """Evaluating how Bitcoin mining interacts with renewable grids and stranded energy.

### 🔌 Green Mining

* **Stranded Energy**: Miners locate near remote hydro/geothermal sources that traditional grids cannot reach.
* **Grid Balancing**: Miners can shut down instantly during civilian demand surges, subsidizing power grids.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 4 \u2014 Scalability, Layer 2s & Wallets",
          iconName: "Briefcase",
          modules: [
            CurriculumModuleModel(
              id: "btc-16",
              title: "Module 16: The Scalability Trilemma",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Why Bitcoin Must Scale in Layers",
              topicContent: """A base settlement layer cannot process billions of transactions per second without sacrificing decentralization.

### ⚖️ Trilemma Balance

* **The Choice**: Security and Decentralization are prioritized on L1.
* **Speed (Scalability)**: Offloaded to specialized secondary processing layers.""",
            ),
            CurriculumModuleModel(
              id: "btc-17",
              title: "Module 17: The Lightning Network Protocol (L2)",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Instant, Near-Zero Fee Bitcoin Payments",
              topicContent: """Lightning allows processing millions of sub-penny transactions off-chain in milliseconds.

### ⚡ Lightning Payment Channels

* **Smart Payment Channels**: Locking Bitcoin in L1 multisig vaults and transacting instantly via digital IOUs.
* **Final Settlement**: Closing the channel posts one final consolidated transaction balance back to the Bitcoin L1.""",
            ),
            CurriculumModuleModel(
              id: "btc-18",
              title: "Module 18: Self-Custody, Hardware Wallets & Nodes",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Mastering Your Personal Monetary Vault",
              topicContent: """To unlock true financial sovereignty, you must maintain personal verification systems.

### 🏢 Custody Tiers

* **Hardware Wallet**: Crucial for large long-term cold savings.
* **Running a Full Node**: Allowing you to broadcast and verify your transactions independently without trusting third-party servers.""",
            ),
            CurriculumModuleModel(
              id: "btc-19",
              title: "Module 19: Advanced Multisig & Inheritance Architectures",
              level: "Advanced",
              duration: "30 Mins",
              topicTitle: "Protecting Generational Family Assets",
              topicContent: """Multisig configurations require signatures from multiple keys to move capital.

### 🗝️ Setup Matrix

* **2-of-3 Multisig**: Requiring 2 keys to sign. One key at home, one at your bank vault, one with a trusted lawyer.
* **Inheritance Protocols**: Clear, physical instructions ensuring heirs can recover keys without unauthorized access.""",
            ),
            CurriculumModuleModel(
              id: "btc-20",
              title: "Module 20: Bitcoin Anonymity, Privacy & CoinJoins",
              level: "Advanced",
              duration: "25 Mins",
              topicTitle: "Pseudonymous vs Anonymous Tracking",
              topicContent: """Every Bitcoin transaction is etched into history publicly; it is not naturally fully anonymous.

### 🕶️ Privacy Best Practices

* **Address Reuse Danger**: Reusing the same address reveals your total stash and transactional links.
* **CoinJoin Protocols**: Merging UTXOs with other users to break the digital tracing chain back to your identity.""",
            ),
          ],
        ),
        PhaseModel(
          name: "Phase 5 \u2014 Hyperbitcoinization & Institutions",
          iconName: "Award",
          modules: [
            CurriculumModuleModel(
              id: "btc-21",
              title: "Module 21: The Institutional Wall: Bitcoin Spot ETFs",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Bridging Wall Street Pipelines",
              topicContent: """Spot ETFs allow institutional retirement funds to access physical Bitcoin price action via traditional brokerage accounts.

### 🏛️ ETF Mechanics

* **Direct Asset Buying**: The fund issuers (BlackRock, Fidelity) must legally acquire and hold physical Bitcoin in cold vaults equivalent to client capital.""",
            ),
            CurriculumModuleModel(
              id: "btc-22",
              title: "Module 22: Corporate Treasury & The MicroStrategy Model",
              level: "Crucial",
              duration: "25 Mins",
              topicTitle: "Replacing Fiat Reserves with Pristine Collateral",
              topicContent: """Companies are replacing decaying fiat cash reserves on their corporate balance sheets with Bitcoin.

### 🏢 Corporate Reserve

* **Treasury Asset**: Holding Bitcoin prevents annual corporate inflation depreciation.
* **Debt Leverage**: Issuing convertible corporate bonds to acquire harder collateral assets.""",
            ),
            CurriculumModuleModel(
              id: "btc-23",
              title: "Module 23: Nation-State Adoption & Legal Tender",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "The El Salvador Paradigm Shift",
              topicContent: """Nations are declaring Bitcoin legal tender to gain financial autonomy and attract investment.

### 🇸🇻 Sovereign Adoption

* **El Salvador (2021)**: The first nation declaring Bitcoin legal tender alongside the USD.
* **Volcanic Mining**: Harnessing natural geothermal energy to mine Bitcoin direct to state coffers.""",
            ),
            CurriculumModuleModel(
              id: "btc-24",
              title: "Module 24: Valuation Models: PlanB, Realized Cap & Thermocap",
              level: "Crucial",
              duration: "30 Mins",
              topicTitle: "Measuring the Intrinsic Worth of Data",
              topicContent: """How do you model value for an asset without dividend yield or direct cashflows?

### 📈 Bitcoin Valuations

* **Realized Cap**: Pricing each coin UTXO based on when it was last moved, removing inactive/lost coins from calculation.
* **Delta / Top Models**: Historical algorithmic indicators signaling macro market cycle extremes.""",
            ),
            CurriculumModuleModel(
              id: "btc-25",
              title: "Module 25: Hyperbitcoinization & The Orange Future",
              level: "Crucial",
              duration: "35 Mins",
              topicTitle: "Visualizing a World on a Bitcoin Standard",
              topicContent: """What does society look like when money cannot be debased, manipulated, or censored by authorities?

### 🌍 The Orange Horizon

* **Low Time Preference**: Saving becomes viable, encouraging long-term societal building instead of rampant, cheap consumption.
* **Decentralized Prosperity**: Global frictionless payment parity for every human without discrimination.""",
            ),
          ],
        ),
      ],
    ),
  ];
}
