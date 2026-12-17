import tkinter as tk
import psycopg2

# Minimal connection parameters
conn = psycopg2.connect(host="localhost", dbname="postgres", user="postgres", password="your_password")
conn.autocommit = True

# Configuration for low-level INSERT procedures: (Procedure Name, [Field Labels])
PROCEDURES = {
    "add_composition": ["title", "listen_link", "length"],
    "add_album": ["name", "release_year", "release_country"],
    "add_performer": ["name", "country"],
    "add_musician": ["first_name", "last_name"],
    "add_role": ["role"],
    "apply_genre": ["comp_id", "genre_name"],
    "link_composition_album": ["comp_id", "album_id"],
    "add_album_to_label": ["album_id", "label_name"],
    "add_album_to_performer": ["album_id", "performer_id"],
    "add_band_members": ["performer_id", "musician_id", "role"]
}

# Safe single-table targets for UPDATE and DELETE: (Table, PK Column, Editable Columns)
TABLES = {
    "composition": ("id_composition", ["title", "listen_link", "length"]),
    "album": ("album_id", ["name", "release_year", "release_country"]),
    "performer": ("performer_id", ["name", "country"]),
    "musicians": ("musician_id", ["first_name", "last_name"])
}

def show_msg(msg):
    win = tk.Tk()
    win.title("Сообщение")
    tk.Label(win, text=msg).pack(padx=15, pady=15)
    tk.Button(win, text="OK", command=win.destroy).pack(pady=5)

def fill_listbox(cur):
    listbox.delete(0, tk.END)
    cols = [d[0] for d in cur.description]
    listbox.insert(tk.END, " | ".join(cols))
    listbox.insert(tk.END, "-" * 90)
    for row in cur.fetchall():
        listbox.insert(tk.END, " | ".join(str(v) for v in row))

def load_view(*args):
    try:
        with conn.cursor() as cur:
            cur.execute(f"SELECT * FROM {view_var.get()} LIMIT 200;")
            fill_listbox(cur)
    except Exception as e:
        show_msg(str(e))

def run_search():
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM find_tracks(%s);", (entry_search.get(),))
            fill_listbox(cur)
    except Exception as e:
        show_msg(str(e))

# --- Dynamic INSERT Form (Low-Level Procedures) ---
insert_entries = []

def rebuild_insert_fields(*args):
    for w in frame_fields.winfo_children():
        w.destroy()
    insert_entries.clear()
    for field in PROCEDURES[proc_var.get()]:
        tk.Label(frame_fields, text=field + ":").pack(side=tk.LEFT)
        ent = tk.Entry(frame_fields, width=14)
        ent.pack(side=tk.LEFT, padx=3)
        insert_entries.append(ent)

def run_insert():
    proc = proc_var.get()
    vals = [e.get() for e in insert_entries]
    placeholders = ", ".join(["%s"] * len(vals))
    try:
        with conn.cursor() as cur:
            cur.execute(f"CALL {proc}({placeholders});", vals)
        load_view()
    except Exception as e:
        show_msg(str(e))

# --- Safe Single-Table UPDATE & DELETE (Preserves Hierarchy) ---
def run_update():
    tbl = tbl_var.get()
    pk_col, _ = TABLES[tbl]
    col = entry_upd_col.get().strip()
    val = entry_upd_val.get()
    rec_id = entry_id.get().strip()
    try:
        with conn.cursor() as cur:
            cur.execute(f"UPDATE {tbl} SET {col} = %s WHERE {pk_col} = %s;", (val, rec_id))
        load_view()
    except Exception as e:
        show_msg(str(e))

def run_delete():
    tbl = tbl_var.get()
    pk_col, _ = TABLES[tbl]
    rec_id = entry_id.get().strip()
    try:
        with conn.cursor() as cur:
            cur.execute(f"DELETE FROM {tbl} WHERE {pk_col} = %s;", (rec_id,))
        load_view()
    except Exception as e:
        show_msg(str(e))

# ================= GUI LAYOUT (Minimal Tkinter) =================
root = tk.Tk()
root.title("Музыкальная база данных")

# 1. READ & SEARCH
frame_top = tk.Frame(root)
frame_top.pack(pady=5)

tk.Label(frame_top, text="Представление:").pack(side=tk.LEFT)
view_var = tk.StringVar(value="v_composition_info")
views = ["v_composition_info", "v_composition_genres", "v_band_lineup", "v_publishing", "v_rating_details"]
tk.OptionMenu(frame_top, view_var, *views, command=load_view).pack(side=tk.LEFT, padx=5)

tk.Label(frame_top, text="Поиск (find_tracks):").pack(side=tk.LEFT)
entry_search = tk.Entry(frame_top, width=18)
entry_search.pack(side=tk.LEFT, padx=3)
tk.Button(frame_top, text="Найти", command=run_search).pack(side=tk.LEFT)
tk.Button(frame_top, text="Обновить", command=load_view).pack(side=tk.LEFT, padx=3)

# 2. DATA DISPLAY
listbox = tk.Listbox(root, width=115, height=18)
listbox.pack(padx=10, pady=5)

# 3. CREATE (CALL Low-Level Procedures)
tk.Label(root, text="Добавление / Связывание (CALL процедуры):").pack()
frame_ins = tk.Frame(root)
frame_ins.pack(pady=3)

proc_var = tk.StringVar(value="add_composition")
tk.OptionMenu(frame_ins, proc_var, *PROCEDURES.keys(), command=rebuild_insert_fields).pack(side=tk.LEFT)

frame_fields = tk.Frame(frame_ins)
frame_fields.pack(side=tk.LEFT, padx=5)
rebuild_insert_fields()

tk.Button(frame_ins, text="Выполнить CALL", command=run_insert).pack(side=tk.LEFT)

# 4. UPDATE & DELETE (Direct by Surrogate ID)
tk.Label(root, text="Изменение / Удаление по ID (без нарушения иерархии):").pack()
frame_mod = tk.Frame(root)
frame_mod.pack(pady=5)

tbl_var = tk.StringVar(value="composition")
tk.OptionMenu(frame_mod, tbl_var, *TABLES.keys()).pack(side=tk.LEFT)

tk.Label(frame_mod, text="ID:").pack(side=tk.LEFT)
entry_id = tk.Entry(frame_mod, width=6)
entry_id.pack(side=tk.LEFT, padx=3)

tk.Label(frame_mod, text="Поле:").pack(side=tk.LEFT)
entry_upd_col = tk.Entry(frame_mod, width=12)
entry_upd_col.pack(side=tk.LEFT, padx=3)

tk.Label(frame_mod, text="Новое значение:").pack(side=tk.LEFT)
entry_upd_val = tk.Entry(frame_mod, width=16)
entry_upd_val.pack(side=tk.LEFT, padx=3)

tk.Button(frame_mod, text="Изменить (UPDATE)", command=run_update).pack(side=tk.LEFT, padx=3)
tk.Button(frame_mod, text="Удалить (DELETE)", command=run_delete).pack(side=tk.LEFT, padx=3)

load_view()
root.mainloop()
