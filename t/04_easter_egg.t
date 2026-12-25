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

    for my $time ('2026/12/24 00:00', '2026/12/25 23:59') {
	my @now = ('--now', $time);
	my $xmas = week(@now, @off, '--xmas');
	isnt $xmas, week(@now, @off), "$time: --xmas has its own colors";
	is week(@now), $xmas, "$time: by default";
	is week(@now, '--green'), $xmas, "$time: over a theme";
	is week(@now, '--cm', 'DAYS=000/555,DOW_CW=R', '-W'),
	   week(@now, @off, '--xmas', '-W'), "$time: over --cm";
	is week(@now, @off, '--green'), week(@now, '--green', @off),
	   "$time: disabled";
	for my $date (qw(2026/12/25 12/24 2026)) {
	    is week(@now, $date), week(@now, @off, $date),
	       "$time: not when $date is given";
	}
    }

    for my $time ('2026/12/23 23:59', '2026/12/26 00:00', '2026/11/25') {
	my @now = ('--now', $time);
	is week(@now), week(@now, @off), "$time: not on other days";
    }

    is week(@off, '--now', '2026/7/1'), week(@off, '2026/7/1'),
	"--now is as the date";

    is week('--now', '2026/12/25', '--colordump'), week('--colordump', @off),
	"--colordump";

    for my $opt (qw(--xmas --xmas-rev --xmas-gold)) {
	isnt week(@off, $opt, '2026/7/1'), week(@off, '2026/7/1'), $opt;
    }
}

done_testing;
