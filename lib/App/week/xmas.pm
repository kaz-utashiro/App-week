package App::week::xmas;

use strict;
use warnings;
use utf8;

1;

__DATA__

define 白 #fff
define 赤 #b3142b
define 緑 #165b33
define 金 #cfb077

# Use "expand", not "option", for the parts: the easter egg takes the
# definition of --xmas directly.

expand --xmas-dow \
	--cm DOW_SU=DOW_WE=DOW_SA=白/赤 \
	--cm DOW_MO=DOW_TH=DOW_CW=白/緑 \
	--cm DOW_TU=DOW_FR=緑/金

expand --xmas-common \
	--cm *MONTH=*DAYS=白/緑 \
	--cm WEEK=/緑 \
	--xmas-dow

option --xmas \
	--xmas-common \
	--cm FRAME=白/赤 \
	--cm THISDAY=D;白/赤,THISMONTH=THISDAYS=THISWEEK=緑/白

option --xmas-rev \
	--xmas-common \
	--cm FRAME=赤/白 \
	--cm THISDAY=D;赤/白,THISMONTH=THISDAYS=THISWEEK=白/赤

option --xmas-gold     --xmas     --cm FRAME=/金
option --xmas-gold-rev --xmas-rev --cm FRAME=/金
