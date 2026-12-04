#===================================================================
# Copyright (c) 2005-2008 Richard DJE. All rights reserved.
#
# This Perl module is free software, you may redistribute it and/or 
# modify it under the same terms as Perl itself.
#===================================================================
package PathSearch;

use 5.010;
use strict;
use warnings;

use Cwd qw(abs_path getcwd realpath);
use File::Basename qw(dirname);
use File::Find qw(find);
use File::Spec;

# Resolve the loaded module while its relative filename still has its original cwd.
my $module_path = abs_path(__FILE__);

sub new { bless {}, ref($_[0]) || $_[0] }

sub _initial_search_directories {
    die 'Cannot locate the loaded PathSearch module' unless defined $module_path;
    my $root = realpath(File::Spec->catdir(dirname($module_path), File::Spec->updir()));
    opendir(my $directory, $root) or die "can't opendir $root: $!";
    closedir $directory;

    my %excluded = map { File::Spec->canonpath(File::Spec->catdir($root, @$_)) => 1 }
        ['.git'], ['.linkedspec-data'], ['rust', 'target'], ['dart', '.dart_tool'], ['dart', 'build'];
    my $cwd = getcwd();
    my @directories;
    find(sub {
        my $path = $File::Find::name;
        if ($excluded{File::Spec->canonpath($path)}) {
            $File::Find::prune = 1;
            return;
        }
        push @directories, $path if -d;
    }, $root);

    my %seen;
    return [grep { defined($_) && !$seen{$_}++ } $cwd, sort @directories];
}

sub go {
    my ($this, $basename, $extension, @more_search_dir) = @_;
    return undef unless $basename;

    state $search_path = _initial_search_directories();
    if (@more_search_dir) {
        my %seen = map { $_ => 1 } @$search_path;
        push @$search_path, grep { defined($_) && -d $_ && !$seen{$_}++ } @more_search_dir;
    }

    my $base_ext = $basename . ($extension ? ".$extension" : '.conf');
    foreach my $directory (@$search_path) {
        my $candidate = File::Spec->catfile($directory, $base_ext);
        return $candidate if -f $candidate;
    }

    warn "\n(PathSearch) -W Unable to find file '$base_ext' in \n** @$search_path **, ";
    return undef;
}

1;
