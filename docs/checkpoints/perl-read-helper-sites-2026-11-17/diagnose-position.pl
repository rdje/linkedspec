use strict;
use warnings;
use JSON::PP ();
sub pos { return [1, 1, 1] }
sub source_position { return [1, 1, 1] }
my $subject = 'input';
my $ambiguous = pos($subject);
my $qualified = source_position($subject);
print JSON::PP->new->canonical->encode({ambiguous => $ambiguous, qualified => $qualified}), "\n";
