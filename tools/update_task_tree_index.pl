#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($RealBin);
use Getopt::Long qw(GetOptions);

my $tree;
GetOptions('tree=s' => \$tree) or die "usage: perl tools/update_task_tree_index.pl --tree TREE\n";
die "usage: perl tools/update_task_tree_index.pl --tree TREE\n" if !defined($tree) || @ARGV;
exec 'python3', '-I', '-B', "$RealBin/task_tree_index.py", '--tree', $tree, '--write';
die "cannot start task-index generator: $!\n";
