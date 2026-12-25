use v5.24;
use warnings;
use utf8;
use Test::More;
use File::Spec;

use lib '.';
use t::Util;
$Script::lib    = File::Spec->rel2abs('lib');
$Script::script = File::Spec->rel2abs('script/week');

sub week {
    my $week = Script->new([@_])->run;
    is $week->status, 0, "week @_";
    $week->result;
}

SKIP: {
    local %ENV = %ENV;
    $ENV{LANG} = $ENV{LC_ALL} = 'C';

    `cal`;
    if ($? != 0) {
	skip "cal command execution error.", 1;
    }

    my @off = qw(--no-easter-egg);

    for my $date (qw(2026/12/24 2026/12/25)) {
	my $xmas = week(@off, '--xmas', $date);
	isnt $xmas, week(@off, $date), "$date: --xmas has its own colors";
	is week($date), $xmas, "$date: by default";
	is week('--green', $date), $xmas, "$date: over a theme";
	is week('--cm', 'DAYS=000/555,DOW_CW=R', '-W', $date),
	   week(@off, '--xmas', '-W', $date), "$date: over --cm";
	is week(@off, '--green', $date), week('--green', @off, $date),
	   "$date: disabled";
    }

    for my $date (qw(2026/12/23 2026/12/26 2026/11/25 2026/1/24)) {
	is week($date), week(@off, $date), "$date: not on other days";
    }

    is week('--colordump', '2026/12/25'), week('--colordump', @off),
	"--colordump";

    for my $opt (qw(--xmas --xmas-rev --xmas-gold)) {
	isnt week(@off, $opt, '2026/7/1'), week(@off, '2026/7/1'), $opt;
    }
}

done_testing;
