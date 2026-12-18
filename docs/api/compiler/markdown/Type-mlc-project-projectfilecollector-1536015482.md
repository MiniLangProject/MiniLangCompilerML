# `mlc.project.ProjectFileCollector`

[Home](README.md) · [Source file](File-mlc-project-ml-1332928426.md)

<a id="struct-struct-mlc-project-projectfilecollector-struct-projectfilecollector-mlc-project-ml-423803463"></a>
## ProjectFileCollector

```ml
struct ProjectFileCollector
```

Capacity-backed, indexed state for one recursive source-tree traversal.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/project.ml#L126)

## Members

<a id="field-field-mlc-project-projectfilecollector-files-files-mlc-project-ml-465802101"></a>
### files

```ml
files
```

Files associated with `ProjectFileCollector`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/project.ml#L128)

<a id="field-field-mlc-project-projectfilecollector-output-path-output-path-mlc-project-ml-1160902366"></a>
### output_path

```ml
output_path = ""
```

The current build artifact must not invalidate its own cache entry.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/project.ml#L134)

<a id="field-field-mlc-project-projectfilecollector-seen-dirs-seen-dirs-mlc-project-ml-95422709"></a>
### seen_dirs

```ml
seen_dirs
```

Seen dirs associated with `ProjectFileCollector`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/project.ml#L132)

<a id="field-field-mlc-project-projectfilecollector-seen-files-seen-files-mlc-project-ml-987821071"></a>
### seen_files

```ml
seen_files
```

Seen files associated with `ProjectFileCollector`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/project.ml#L130)
