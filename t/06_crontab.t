use v5.24;
use warnings;
use utf8;
use Test::More;
use File::Spec;
use File::Temp qw(tempdir);

use lib '.';
use t::Util;
$Script::lib    = File::Spec->rel2abs('lib');
$Script::script = File::Spec->rel2abs('script/week');

local %ENV = %ENV;
$ENV{LANG} = $ENV{LC_ALL} = 'C';
$ENV{HOME} = tempdir(CLEANUP => 1);
delete $ENV{XDG_CONFIG_HOME};

`cal`;
plan skip_all => "cal command execution error." if $? != 0;

sub rc {
    open my $fh, '>', "$ENV{HOME}/.weekrc" or die;
    print $fh @_;
    close $fh or die;
}

sub week {
    my $week = Script->new([@_])->run;
    is $week->status, 0, "week @_";
    $week->result;
}

my @off = qw(--no-egg);
my @mon = ('--now', '2026/7/6');
my @tue = ('--now', '2026/7/7');
my @sun = ('--now', '2026/7/5 20:00');

rc <<'END';
option default --colormap THISDAY=R
option --mine --cm FRAME=000/555
__PERL5__
push @App::week::CRONTAB,
    [ '* *     * *  1' => qw(--green) ],
    [ '* *     * *  2' => qw(--mine --cm DAYS=555/000) ],
    [ '* 18-23 * *  0' => qw(--theme giants) ],
    [ '* *     * 12 *' => qw(--mono) ],
    [ '* * 9 9 * force' => qw(--mono) ],
    ;
END

is week(@mon), week(@mon, @off, '--green'), "day of the week";
is week(@mon, '--mono'), week(@mon, @off, '--green', '--mono'), "under the command line";
is week(@mon, '--cm', 'FRAME=R'), week(@mon, @off, '--green', '--cm', 'FRAME=R'), "under --cm";
is week('-Mcolors', @mon, '--mono'), week(@mon, @off, '--green', '--mono'), "with -M";
is week(@mon, '--colordump'), week(@mon, @off, '--colordump'), "--colordump";
is week('--now', '2026/9/9', '--green'), week('--now', '2026/9/9', @off, '--green', '--mono'), "force";
is week(@mon, '--green'), week(@mon, @off, '--green'), "module already loaded";
is week(@mon, '2026/8/3'), week(@mon, @off, '2026/8/3'), "not when a date is given";
is week(@tue), week(@tue, @off, '--mine', '--cm', 'DAYS=555/000'), "own option and --cm";
is week(@sun), week(@sun, @off, '--theme', 'giants'), "--theme";
is week('--now', '2026/7/5 12:00'), week('--now', '2026/7/5 12:00', @off), "out of the hours";
is week('--now', '2026/12/25'), week('--now', '2026/12/25', @off, '--xmas'), "the first one is used";
is week('--now', '2026/12/27'), week('--now', '2026/12/27', @off, '--mono'), "the last one";

# the last option by default is over all, but not over force
rc <<'END';
option default --mono $<move> --cm THISDAY=555/500
__PERL5__
push @App::week::CRONTAB, [ '* * * * 1' => qw(--green) ], [ '* * * * 2 force' => qw(--green) ];
END
{
    my @last = ('--cm', 'THISDAY=555/500');
    my @plain = (@off, '--green', @last);
    is week(@mon), week(@mon, @plain), "over the default, under the last one";
    my $force = week(@tue);
    rc "";
    is $force, week(@tue, @off, "--green"), "force over the last one";
}

# every color option in the default module
{
    require App::week::default;
    my $file = $INC{'App/week/default.pm'};
    open my $fh, '<', $file or die;
    my $data = do { local $/; <$fh> } =~ s/\\\n//gr;
    my @option = map { grep /^--/, split ' ' } $data =~ /^autoload -M(.*)/mg;
    cmp_ok @option, '>', 20, "color options";
    for my $opt (@option) {
	rc "__PERL5__\n\@App::week::CRONTAB = ([ '* * * * *', '$opt' ]);\n";
	is week(@mon), week(@mon, @off, $opt), "$opt";
    }
}

for my $row ("'* * * * *', '--nosuch'", "'* * * * *', '-W'", "'* * *', '--green'", "'* * * * * foo', '--green'") {
    rc "__PERL5__\n\@App::week::CRONTAB = ([ $row ]);\n";
    my $week = Script->new([@mon])->run;
    isnt $week->status, 0, "$row: error";
    like $week->result, qr/error/, "$row: message";
}

rc "__PERL5__\n\@App::week::CRONTAB = ();\n";
is week('--now', '2026/12/25'), week('--now', '2026/12/25', @off), "empty";

done_testing;
