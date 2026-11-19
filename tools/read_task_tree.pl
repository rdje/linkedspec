#!/usr/bin/env perl
use strict;
use warnings;
use FindBin qw($RealBin);
use Getopt::Long qw(GetOptions);

my ($tree, $id);
GetOptions('tree=s' => \$tree, 'id=s' => \$id)
    or die "usage: perl tools/read_task_tree.pl --tree TREE --id STABLE-ID\n";
die "usage: perl tools/read_task_tree.pl --tree TREE --id STABLE-ID\n"
    if !defined($tree) || !defined($id) || @ARGV;
exec 'python3', '-I', '-B', "$RealBin/task_tree_index.py", '--tree', $tree, '--lookup', $id;
die "cannot start task lookup: $!\n";
