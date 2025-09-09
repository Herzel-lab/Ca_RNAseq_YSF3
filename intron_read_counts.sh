#! /bin/sh

# Arguments passed to the script
BAM=$1
ANNO=$2
OUT=$3

FOLDERNAME="$OUT"_intronCounts

mkdir $FOLDERNAME
cd $FOLDERNAME

# Extract first and second reads separately
samtools view -h -b -f 0x40 $BAM > r1.bam
samtools view -h -b -f 0x80 $BAM > r2.bam


# Verify BAM content (Optional: you can comment out the next line after testing)
samtools view r1.bam | head
samtools view r2.bam | head


# Overlap first reads (strand-specific) with intron annotations
bedtools intersect -bed -a r1.bam -b $ANNO -S -wo | awk '$NF >= 3' > ol1

# Overlap second reads (strand-specific) with intron annotations
bedtools intersect -bed -a r2.bam -b $ANNO -s -wo | awk '$NF >= 3' > ol2


# Count per intron: this command counts the number of overlapping reads per intron
awk '$NF >= 3 { count[$16]++ } END { for (key in count) print key, count[key] }' ol1 ol2 > ol

# Count total reads overlapping introns from both files
wc -l ol1 | awk '{ print $1 }' > countsG1
wc -l ol2 | awk '{ print $1 }' > countsG2

# Add the counts together for total introns
paste countsG1 countsG2 | awk '{ print "total_introns\t"$1+$2 }' > totalG

# Count total mapped reads
samtools view r1.bam | wc -l > counts1
samtools view r2.bam | wc -l > counts2
paste counts1 counts2 | awk '{ print "total_mapped\t"$1+$2 }' > total

# Merge results into a final file
cat total totalG ol > "${OUT}_readsPerIntron.txt"

# Cleanup temporary files
rm counts1 counts2 countsG1 countsG2 total totalG r1.bam r2.bam ol ol1 ol2
