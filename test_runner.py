import subprocess

with open('Main.java', 'r') as f:
    code = f.read()

test1 = """5 5
I I E E E
E B E E B
E B E B B
E B E E B
E E E L L"""

p1 = subprocess.run(['java', 'Main'], input=test1, capture_output=True, text=True)
print('Test 1 output:', repr(p1.stdout), 'stderr:', repr(p1.stderr))

test2 = """6 6
I I I E E E
E B E E E E
E E E E E E
E E E E B E
E E E E E E
L L L E B E"""

p2 = subprocess.run(['java', 'Main'], input=test2, capture_output=True, text=True)
print('Test 2 output:', repr(p2.stdout), 'stderr:', repr(p2.stderr))

