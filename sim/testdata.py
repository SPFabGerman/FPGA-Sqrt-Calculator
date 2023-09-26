import random
import struct
import sqrt_reference

def generate_ref(num=100, maximum=0xFFFF):

    # clear files
    open('input.bin', mode='w').close()
    open('output.bin', mode='w').close()

    seed = random.randint(0,1<<16)
    print(f"using seed {seed}")
    random.seed(seed)

    inputs = [random.randint(1, maximum) for _ in range(num)] # Check random values to ensure that we deal with timing correctly
    inputs = inputs + list(range(maximum)) # Comprehensive check over all numbers

    print("write input values...")
    with open('input.bin', mode='ab') as f:
        for word in inputs:
            f.write(struct.pack('>I', word))

    print("write output values...")
    with open('output.bin', mode='ab') as f:
        for word in inputs:
            word = sqrt_reference.tobin(sqrt_reference.tableroot(word))
            f.write(struct.pack('>I', word))

    print("...done")


def main():
    generate_ref()


if __name__ == "__main__":
    main()
