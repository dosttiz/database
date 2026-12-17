import tkinter as tk
import psycopg2

conn = psycopg2.connect(host="localhost", dbname="music_database", user="postgres", password="postgres")
conn.autocommit = True

PROCEDURES = {
    "add_composition": ["title", "listen_link", "length"],
    "add_album": ["name", "release_year", "release_country"],
    "add_performer": ["name", "start_date", "end_date", "country"],
    "add_musician": ["first_name", "last_name", "country"],
    "add_publisher": ["publisher_name", "country", "independent", "email"],
    "add_role": ["role"],
    "apply_genre": ["comp_id", "genre_name"],
    "link_composition_album": ["comp_id", "album_id"],
    "add_album_to_label": ["album_id", "label_name"],
    "add_album_to_performer": ["album_id", "performer_id"],
    "add_band_members": ["performer_id", "musician_id", "role"],
    "add_rating": ["p_composition_id", "p_mark", "p_author", "p_comment"]
}

TABLES = {
    "composition": ("id_composition", ["title", "listen_link", "length", "mean_rating"]),
    "album": ("album_id", ["name", "release_year", "release_country"]),
    "performer": ("performer_id", ["name", "start_date", "end_date", "country"]),
    "musicians": ("musician_id", ["first_name", "last_name", "country"]),
    "publisher": ("publisher_name", ["country", "independent", "email"]),
    "rating": ("rating_number", ["composition_id", "mark", "author", "comment"]),
    "roles": ("role")
}

LINK_TABLES = {
    "contents": ["composition_id", "album_id"],
    "discography": ["album_id", "performer_id"],
    "genre_distributions": ["composition_id", "name_genre"],
    "label_collection": ["album_id", "albel_name"],
    "bands": ["performer_id", "musician_id", "role"]   
}

unlink_entries = []

def rebuild_unlink_fields(*args):
    for w in frame_unlink_fields.winfo_children():
        w.destroy()
    unlink_entries.clear()
    for col in LINK_TABLES[link_tbl_var.get()]:
        tk.Label(frame_unlink_fields, text=col + ':').pack(side=tk.LEFT)
        ent = tk.Entry(frame_unlink_fields, width=12)
        ent.pack(side=tk.LEFT, padx=3)
        unlink_entries.append(ent)

def run_unlink():
    tbl = link_tbl_var.get()
    cols = LINK_TABLES[tbl]
    vals = [e.get().strip() for e in unlink_entries]
    where_clause = " AND ".join([f"{c} = %s" for c in cols]) 
    try:
        with conn.cursor() as cur:
            cur.execute(f"DELETE FROM {tbl} WHERE {where_clause};", vals)
        load_view()
    except Exception as e:
        show_msg(str(e))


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


root = tk.Tk()
root.title("Музыкальная база данных")

frame_top = tk.Frame(root)
frame_top.pack(pady=5)

tk.Label(frame_top, text="Представление:").pack(side=tk.LEFT)
view_var = tk.StringVar(value="v_composition_info")
views = ["v_composition_info", "v_composition_genre", "v_musicians_bands", "v_publishing", "v_ratings"]
tk.OptionMenu(frame_top, view_var, *views, command=load_view).pack(side=tk.LEFT, padx=5)

tk.Label(frame_top, text="Поиск (find_tracks):").pack(side=tk.LEFT)
entry_search = tk.Entry(frame_top, width=18)
entry_search.pack(side=tk.LEFT, padx=3)
tk.Button(frame_top, text="Найти", command=run_search).pack(side=tk.LEFT)
tk.Button(frame_top, text="Обновить", command=load_view).pack(side=tk.LEFT, padx=3)

listbox = tk.Listbox(root, width=200, height=18)
listbox.pack(padx=10, pady=5)

tk.Label(root, text="Добавление / Связывание (CALL процедуры):").pack()
frame_ins = tk.Frame(root)
frame_ins.pack(pady=3)

proc_var = tk.StringVar(value="add_composition")
tk.OptionMenu(frame_ins, proc_var, *PROCEDURES.keys(), command=rebuild_insert_fields).pack(side=tk.LEFT)

frame_fields = tk.Frame(frame_ins)
frame_fields.pack(side=tk.LEFT, padx=5)
rebuild_insert_fields()

tk.Button(frame_ins, text="Выполнить CALL", command=run_insert).pack(side=tk.LEFT)

tk.Label(root, text="Изменение / Удаление по ID").pack()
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

tk.Label(root, text="Удаление+Изменение связи, для изменения удалить старую и вызвать процедуру").pack()
frame_unlink = tk.Frame(root)
frame_unlink.pack(pady=5)

link_tbl_var = tk.StringVar(value="contents")
tk.OptionMenu(frame_unlink, link_tbl_var, *LINK_TABLES.keys(), command=rebuild_unlink_fields).pack(side=tk.LEFT)

frame_unlink_fields = tk.Frame(frame_unlink)
frame_unlink_fields.pack(side=tk.LEFT, padx=5)
rebuild_unlink_fields()

tk.Button(frame_unlink, text="Удалить связь", command=run_unlink).pack(side=tk.LEFT)

load_view()
root.mainloop()
