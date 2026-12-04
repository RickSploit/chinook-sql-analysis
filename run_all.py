import sqlite3,glob
c=sqlite3.connect("chinook.sqlite")
for f in sorted(glob.glob("queries/*.sql")):
    print("##",f)
    cur=c.execute(open(f).read())
    print([d[0] for d in cur.description])
    for r in cur.fetchall(): print(r)
