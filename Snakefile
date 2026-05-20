configfile: "config.yaml"

SAMPLES = [
    "A01_S1_L001",
    "A02_S2_L001",
    "A03_S3_L001",
    "A04_S4_L001",
    "A05_S5_L001",
    "A06_S6_L001",
    "A07_S7_L001",
    "A08_S8_L001",
    "A09_S9_L001",
    "A10_S10_L001"
]

rule all:
    input:
        expand("aligned/{sample}.bam", sample=SAMPLES),
        expand("deduplicated/{sample}.bam", sample=SAMPLES),
        expand("variants/{sample}.vcf", sample=SAMPLES)

rule align_reads:
    input:
        fastq1 = "dataset/{sample}_R1_001.fastq.gz",
        fastq2 = "dataset/{sample}_R2_001.fastq.gz",
        reference = config["reference_genome"]
    output:
        bam = "aligned/{sample}.bam"
    shell:
        "bwa mem {input.reference} {input.fastq1} {input.fastq2} | samtools view -Sb - > {output.bam}"

rule mark_duplicates:
    input:
        bam = "aligned/{sample}.bam"
    output:
        bam = "deduplicated/{sample}.bam",
        metrics = "deduplicated/{sample}_metrics.txt"
    shell:
        "gatk MarkDuplicates -I {input.bam} -O {output.bam} -M {output.metrics} --REMOVE_DUPLICATES true"

rule variant_calling:
    input:
        bam = "deduplicated/{sample}.bam",
        reference = config["reference_genome"]
    output:
        vcf = "variants/{sample}.vcf"
    shell:
        "gatk HaplotypeCaller -R {input.reference} -I {input.bam} -O {output.vcf}"