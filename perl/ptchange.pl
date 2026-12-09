#!/usr/bin/env perl

# Usage: ptchange.pl <InputPtFile> [OutputClockFile] [OutputPtFile]

use warnings;
use Cwd qw(abs_path);
use Errno qw(EEXIST ENOENT);
use Fcntl qw(O_CREAT O_EXCL O_WRONLY S_ISDIR S_ISREG);
use File::Basename qw(fileparse);
use File::Spec;
use File::Temp;
use FindBin qw($RealBin);

my $delimiter		= qr/\s\\\n\s|\s/o;
my $spep_def		= qr#\{?[\w/\[\]\.]+\}?#o; 
my $spep_spec		= qr#$delimiter?$spep_def#o; 
my $spep_list		= qr#$spep_spec+#o; 
my $spep_obj_list	= qr#\{$spep_list\}#o; 
my $get_cmds		= qr#get_pins|get_ports|get_clocks#o; 
my $spep_obj_list_spec	= qr#\[$get_cmds $delimiter $spep_obj_list\]#xo; 
my $from_statement	= qr#$delimiter -from $delimiter $spep_obj_list_spec#xo;
my $to_statement	= qr#$delimiter -to $delimiter $spep_obj_list_spec#xo;
my $through_statement	= qr#$delimiter -through     $delimiter $spep_obj_list_spec#xo;
my $set_false_path	= qr#set_false_path#o;
my $misc_op		= qr#$delimiter-(?:setup|hold|rise|fall|reset_path)#o;
my $sfp_re	    	= qr#$set_false_path
	  	             $misc_op*
			     $from_statement?
			     $through_statement*
			     $to_statement?
	  	            #mxo;

my $ftt_statement	= qr#$delimiter -(?:from|to|through) $delimiter $spep_obj_list_spec#xo;
my $sfp_start_capture	= qr#$set_false_path $misc_op*#xo;
my $ftt_start_capture	= qr#$delimiter -(?:from|to|through) $delimiter#xo;
my $spep_obj_list_spec_start_capture	= qr#\[$get_cmds $delimiter#xo; 

my $input_name = $ARGV[0];
defined $input_name or die "[ptchange] -E- An input filename is required.\n";
-f $input_name or die "[ptchange] -E- Input file '$input_name' must be a readable regular file.\n";
open my $input, '<:raw', $input_name
 or die "[ptchange] -E- Cannot open input file '$input_name': $!\n";
my @input_stat = stat $input;
@input_stat && S_ISREG($input_stat[2])
 or die "[ptchange] -E- Input file '$input_name' must be a readable regular file.\n";
my $istr = '';
while (1) {
 my $bytes = read($input, my $chunk, 65536);
 defined $bytes or die "[ptchange] -E- Cannot read input file '$input_name': $!\n";
 last unless $bytes;
 $istr .= $chunk;
}
close $input or die "[ptchange] -E- Cannot close input file '$input_name': $!\n";
length($istr) or die "[ptchange] -E- Input file '$input_name' is empty.\n";

# Removing leading './' character from all pins.
# After this step ports will be those w/o slashe(s)
# in their name.
$istr =~ s/\.\///g;

# Any pins w/o' slashe(s) in their names should be refered to as ports.
$istr =~ s/(\[\s*)get_pins(\s+[\\\{][^\/]+?\}\])/$1get_ports$2/gi;



#--------------------------!!!!!!!!!!!!!!!!!!!!-----------------------
# THESE ARE TEMPORARY CHANGES, TO BE REMOVED WHEN DEALING ONLY WITH
# ORIGINAL ILMS
#--------------------------!!!!!!!!!!!!!!!!!!!!-----------------------
# Need for UMA ILM func mode
$istr =~ s/omap_MSCLKDSPCTS\b/CLK/ig;

# Needed for OMAP ILM HOM mode
# $istr =~ s/(\[\s*)get_clocks(\s+\{?MSPENSTROBEP\b\}?)/$1get_ports$2/ig;
# $istr =~ s/(\[\s*)get_clocks(\s+\{?MSPENSTROBES\b\}?)/$1get_ports$2/ig;
# $istr =~ s/(\[\s*)get_clocks(\s+\{?MSPENSTROBE2S\b\}?)/$1get_ports$2/ig;
# $istr =~ s/(\[\s*)get_clocks(\s+\{?PIDDLDQS\b\}?)/$1get_ports$2/ig;
# $istr =~ s/(\[\s*)get_clocks(\s+\{?PIDDUDQS\b\}?)/$1get_ports$2/ig;

# Needed for OMAP SAM_SYNCSCAL mode
$istr =~ s/^#(\s*create_)/$1/igm; # un-commenting commented create_* commmands
$istr =~ s/(\[\s*get_clocks\s+\{?)shared_rhea_pstrobe\b/$1MSPENSTROBES/ig;
$istr =~ s/(\[\s*get_clocks\s+\{?)private_rhea_pstrobe\b/$1MSPENSTROBEP/ig;
$istr =~ s/(\[\s*get_clocks\s+\{?)shared_rhea_pstrobe2\b/$1MSPENSTROBE2S/ig;
$istr =~ s/(\[\s*get_clocks\s+\{?)fclk_pad\b/$1PIFLCLKBFIN/ig;



#----- The following change it a huge one -----
# Extracting set_false_path commands and also remenbering start/end pairs
# for post-processing purposes.
my @spos = ();
push @spos, 0;
while($istr =~ /$sfp_re/g) {
 push @spos, $-[0], $+[0];
 push @m_sfp_list, $&
}

push @spos, length($istr);


# Identify wrongly formatted set_false_path commands
# and preparing stuffs for correcting those problems.
my $i=0;
my @new_sfp_list;
foreach my $sfp (@m_sfp_list) {
 #----------------------------------------------------------
 # Capturing the start of the set_false_path statement
 # including all $misc_op stuffs
 #----------------------------------------------------------
 my ($mysfp_start)=($sfp =~ /($sfp_start_capture)/m);

 my @all_ftt_objlist=($sfp =~ /($ftt_statement)/mg);
 my @concat_all_ftt=();
 foreach my $ftt (@all_ftt_objlist) {
  my $j=0;
  my ($myftt_start)=($ftt =~ /($ftt_start_capture)/m);

  my ($ftt_spep_obj_list_spec) = ($ftt =~ /($spep_obj_list_spec)/m);
  my ($ftt_sols_start)=($ftt_spep_obj_list_spec =~ /($spep_obj_list_spec_start_capture)/m);
  my ($ftt_spep_obj_list)=($ftt_spep_obj_list_spec =~ /($spep_obj_list)/m);
  
  my @new_ftt=();

  $ftt_spep_obj_list =~ s/\{|\}//g;
  my @objlist = ($ftt_spep_obj_list =~ /($spep_def)/mg);

  my $w_slash = grep /\//, @objlist;
  if($w_slash != scalar(@objlist) && $w_slash != 0) {
   # Changes need to be applied here
   my @w_slash =grep /\//, @objlist;
   my @wo_slash=grep !/\//, @objlist;
   
   #print "Preparing Changes for [SFP#$i][FTT#$j]\n";
   
   push @new_ftt, $myftt_start, [$ftt_sols_start, [@w_slash], [@wo_slash]];
   push @concat_all_ftt, [@new_ftt];
  } else {
   push @concat_all_ftt, $ftt;
  }
 
  $j++
 }

 push @new_sfp_list, [$mysfp_start, @concat_all_ftt];
 $i++
}


# Correcting not correctly formatted set_false_paths commands
# In some cases a given set_false_path command will be split into
# several others.
my $c=0;
my @last_sfp_list=map {&ftt_setup($_, $c++); &allcombs($_)} @new_sfp_list;


my $new_filecontent = &sfp_reinsert(\@spos, \@last_sfp_list, $istr);

# There is one other thing to do before quitting
#
# We need to extract all *get_clocks* statements argument and drive a '.tcl' script to be sourced
# just before applying the modified constraint file.
# The purpose of this file is to create most, if not all, clocks needed at the boundary of the design
my $getclocks_statement = qr#get_clocks$delimiter\{?\w+\}?#o;
my @all_getclocks_statements = ($new_filecontent =~ /($getclocks_statement)/img);
my %uniquify_clocklist;
 foreach (map { /get_clocks/g; /(\w+)/g; $1} @all_getclocks_statements) {
   $uniquify_clocklist{$_} = 1 unless exists $uniquify_clocklist{$_}; 
 }

my @uniquify_clocklist = keys %uniquify_clocklist;
my $repo_root = abs_path(File::Spec->catdir($RealBin, '..'));
defined $repo_root or die "[ptchange] -E- Cannot resolve the checkout directory: $!\n";
my @repo_stat = stat $repo_root;
@repo_stat or die "[ptchange] -E- Cannot identify the checkout volume: $!\n";
my $repo_device = $repo_stat[0];
my $input_identity = file_identity(@input_stat);
my $scratch;
my $output_name = $ARGV[2];
unless (defined $output_name) {
 $scratch = output_scratch_directory($repo_root, $repo_device);
 $output_name = File::Spec->catfile($scratch, 'ptchange-of.txt');
}
my @outputs = (output_destination('constraint', $output_name, $repo_device, $input_identity));
$outputs[0]{content} = $new_filecontent;

if (@uniquify_clocklist) {
 my $clock = output_destination('clock', $ARGV[1], $repo_device, $input_identity);
 my $constraint = $outputs[0];
 if ($clock->{path} eq $constraint->{path} ||
     (defined $clock->{identity} && defined $constraint->{identity} &&
      $clock->{identity} eq $constraint->{identity})) {
  die "[ptchange] -E- Constraint and clock destinations name the same output file.\n";
 }
 $clock->{content} = <<END_OF_SCRIPT;
foreach mypotential_clk [list @uniquify_clocklist] {
 if {[get_ports -q \$mypotential_clk -fi "direction == in"] != ""} {
  echo "(ilm2xls) -I- Defining clock '\$mypotential_clk'"
  create_clock -p 3.56 \$mypotential_clk
  set_propagated_clock \$mypotential_clk
 }
}
END_OF_SCRIPT
 push @outputs, $clock;
}

$scratch //= output_scratch_directory($repo_root, $repo_device);
stage_output($_, $scratch) for @outputs;
install_outputs(@outputs);

sub file_identity {
 my @file_stat = @_;
 return @file_stat ? "$file_stat[0]:$file_stat[1]" : undef;
}

sub output_destination {
 my ($kind, $name, $repo_device, $input_identity) = @_;
 defined $name && length $name
  or die "[ptchange] -E- A $kind output filename is required.\n";
 my ($basename, $parent) = fileparse($name);
 my $label = "$kind output '$name'";
 length $basename or die "[ptchange] -E- The $label must name a file.\n";
 my $dir = abs_path($parent);
 defined $dir && -d $dir && -w $dir && -x $dir
  or die "[ptchange] -E- The parent directory for $label must exist and be writable.\n";
 my @dir_stat = stat $dir;
 @dir_stat && $dir_stat[0] == $repo_device
  or die "[ptchange] -E- The $label must be on the checkout volume.\n";
 my $path = File::Spec->catfile($dir, $basename);
 my @existing = lstat $path;
 @existing || $! == ENOENT or die "[ptchange] -E- Cannot inspect $label: $!\n";
 my $identity = file_identity(@existing);
 if (defined $identity) {
  S_ISREG($existing[2]) && -w $path
   or die "[ptchange] -E- The $label must be a writable regular file.\n";
  $identity ne $input_identity
   or die "[ptchange] -E- The $label is the same file as input.\n";
 }
 my $mode = @existing ? ($existing[2] & 0777) : (0666 & ~umask());
 return {
  label => $label, path => $path, identity => $identity,
  mode => $mode,
 };
}

sub output_scratch_directory {
 my ($dir, $repo_device) = @_;
 for my $component ('.linkedspec-data', 'scratch') {
  $dir = File::Spec->catdir($dir, $component);
  my @info = lstat $dir;
  if (!@info && $! == ENOENT) {
   mkdir($dir) || $! == EEXIST
    or die "[ptchange] -E- Cannot create output staging directory '$dir': $!\n";
   @info = lstat $dir;
  }
  @info && S_ISDIR($info[2]) && $info[0] == $repo_device
   or die "[ptchange] -E- Output staging directory '$dir' must be a directory on the checkout volume.\n";
 }
 return $dir;
}

sub stage_output {
 my ($output, $scratch) = @_;
 my $file = eval { File::Temp->new(TEMPLATE => '.ptchange-XXXXXXXX', DIR => $scratch) }
  or die "[ptchange] -E- Cannot stage $output->{label}: $@";
 binmode $file, ':raw' or die "[ptchange] -E- Cannot set raw mode for $output->{label}: $!\n";
 print {$file} $output->{content} or die "[ptchange] -E- Cannot write $output->{label}: $!\n";
 my @file_stat = stat $file;
 @file_stat or die "[ptchange] -E- Cannot inspect staging file for $output->{label}: $!\n";
 close $file or die "[ptchange] -E- Cannot close $output->{label}: $!\n";
 $output->{staged} = $file;
 $output->{staged_mode} = $file_stat[2] & 0777;
 $output->{staged_identity} = file_identity(@file_stat);
}

sub install_outputs {
 my @outputs = @_;
 my @created;
 my $complete = eval {
  # Reserve new names exclusively so the filesystem detects aliases before
  # any staged content replaces an output.
  for my $output (grep { !defined $_->{identity} } @outputs) {
   my $slot;
   if (!sysopen($slot, $output->{path}, O_WRONLY | O_CREAT | O_EXCL, $output->{mode})) {
    my $exists = $! == EEXIST;
    my $reason = "$!";
    if ($exists) {
     my $identity = file_identity(lstat $output->{path});
     if (defined $identity && grep { $identity eq $_->{created_identity} } @created) {
      die "[ptchange] -E- Constraint and clock destinations name the same output file.\n";
     }
    }
    die "[ptchange] -E- Cannot create $output->{label}: $reason\n";
   }
   my @slot_stat = stat $slot;
   @slot_stat or die "[ptchange] -E- Cannot inspect new $output->{label}: $!\n";
   $output->{created_identity} = file_identity(@slot_stat);
   $output->{mode} = $slot_stat[2] & 0777;
   push @created, $output;
   close $slot or die "[ptchange] -E- Cannot close the reservation for $output->{label}: $!\n";
  }
  for my $output (@outputs) {
   my $identity = file_identity(lstat $output->{path});
   my $expected = $output->{identity} // $output->{created_identity};
   defined $identity && $identity eq $expected
    or die "[ptchange] -E- Destination changed before installing $output->{label}.\n";
   if ($output->{staged_mode} != $output->{mode}) {
    chmod $output->{mode}, $output->{staged}->filename
     or die "[ptchange] -E- Cannot set permissions for $output->{label}: $!\n";
   }
  }
  for my $output (@outputs) {
   rename $output->{staged}->filename, $output->{path}
    or die "[ptchange] -E- Cannot install $output->{label}: $!\n";
   if (defined $output->{created_identity}) {
    $output->{created_identity} = $output->{staged_identity};
   }
  }
  1;
 };
 return if $complete;
 my $failure = $@;
 for my $output (@created) {
  my $identity = file_identity(lstat $output->{path});
  if (defined $identity && $identity eq $output->{created_identity}) {
   unlink $output->{path} or warn "[ptchange] -E- Cannot remove incomplete $output->{label}: $!\n";
  }
 }
 die $failure;
}

sub	allcombs {
my ($aref, $index)=@_;
my @combs;
 
 $index = 0 unless defined($index);

 my $lastindex=scalar(@$aref) -1;
 my $is_arrayref=(ref($aref->[$index]) eq "ARRAY");

 if($index+1 <= $lastindex) {
   my $lowlevel_combs=&allcombs($aref, $index+1);
   if($is_arrayref) {
    foreach my $val (@{$aref->[$index]}) {
      foreach (@$lowlevel_combs) {
        push @combs, $val.$_;
      }
    }
   } else {
    foreach (@$lowlevel_combs) {
      push @combs, ($aref->[$index]).$_;
    }
   }
 } else {
  # Recursion stops here.
  push @combs, ($is_arrayref ? @{$aref->[$index]} : $aref->[$index]);
 }

 return [@combs]
}

sub ftt_setup {
 my ($concat, $index)=@_;

 #print "[ftt_setup] Processing SFP#$index\n";
 my $i=0;
 foreach my $ent (@$concat) {
  #print "[ftt_setup] Looping on SFP#$index entry#$i\n";
  if(ref($ent) eq "ARRAY") {
   #print "[ftt_setup] Splitting one object list for SFP#$index\n";
   $concat->[$i] = [
    		    $ent->[0].$ent->[1][0].'{'.join(" \\\n ", map { /\[|\]/ ? "{$_}": $_} @{$ent->[1][1]}).'}'.']',
		    # For Ports I should take care of replacing the *get_pins* by *get_ports* if any.
    		    $ent->[0].($ent->[1][0] =~ s/get_pins/get_ports/i, $ent->[1][0]).
		    		'{'.join(" \\\n ", map { /\[|\]/ ? "{$_}": $_} @{$ent->[1][2]}).'}'.']',
   		   ]
  }

  $i++
 }
}

sub	sfp_reinsert {
my ($spos, $last_sfp_list, $orig_string)=@_;

 my %spos=(@$spos);
 my $new_string="";

 foreach my $start (sort {$a <=> $b} keys %spos) {
  $new_string .= substr($orig_string, $start, $spos{$start}-$start);

  print "\n" unless ($spos{$start}-$start);

  my $nxt_sfp=shift @$last_sfp_list;
  next unless $nxt_sfp;

  $new_string .= join("\n", @$nxt_sfp);
 }

 return $new_string;
}
