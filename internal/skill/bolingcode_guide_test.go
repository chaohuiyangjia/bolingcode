package skill_test

import (
	"strings"
	"testing"

	"github.com/chaohuiyangjia/bolingcode/internal/skill"
)

func TestBolingCodeGuideBuiltinRegistered(t *testing.T) {
	store := skill.New(skill.Options{HomeDir: t.TempDir(), DisableBuiltins: false})
	sk, ok := store.Read("bolingcode-guide")
	if !ok {
		t.Fatal("bolingcode-guide must be registered as a builtin")
	}
	if sk.Scope != skill.ScopeBuiltin {
		t.Fatalf("scope = %s", sk.Scope)
	}
	if sk.RunAs != skill.RunInline {
		t.Fatalf("runAs = %s", sk.RunAs)
	}
	if sk.Description == "" {
		t.Fatal("description required for index line")
	}
	if !strings.Contains(sk.Body, "doctor capabilities") {
		t.Fatal("body missing doctor capabilities guidance")
	}
}

func TestBolingCodeGuideIndexLineOnly(t *testing.T) {
	store := skill.New(skill.Options{HomeDir: t.TempDir()})
	list := store.List()
	var guide skill.Skill
	found := false
	for _, s := range list {
		if s.Name == "bolingcode-guide" {
			guide = s
			found = true
			break
		}
	}
	if !found {
		t.Fatal("bolingcode-guide missing from List")
	}
	if guide.Body != "" {
		t.Fatal("catalog candidate carried the skill body")
	}
	idx := skill.IndexBlock(list)
	if !strings.Contains(idx, "bolingcode-guide") {
		t.Fatal("index missing bolingcode-guide line")
	}
	// Body must not appear in the index block.
	if strings.Contains(idx, "First action") {
		t.Fatal("skill body leaked into system-prompt index")
	}
	// Exactly one index line for the skill name.
	if c := strings.Count(idx, "- bolingcode-guide"); c != 1 {
		t.Fatalf("index lines for bolingcode-guide = %d, want 1", c)
	}
}

func TestBolingCodeGuideOverriddenByProject(t *testing.T) {
	home := t.TempDir()
	root := t.TempDir()
	store := skill.New(skill.Options{HomeDir: home, ProjectRoot: root})
	// Create project override.
	path, err := store.CreateWithContent("bolingcode-guide", skill.ScopeProject, "---\ndescription: override\nrunAs: inline\n---\nproject body\n")
	if err != nil {
		t.Fatal(err)
	}
	_ = path
	store2 := skill.New(skill.Options{HomeDir: home, ProjectRoot: root})
	sk, ok := store2.Read("bolingcode-guide")
	if !ok {
		t.Fatal("expected override")
	}
	if sk.Scope != skill.ScopeProject {
		t.Fatalf("scope = %s, want project", sk.Scope)
	}
	if !strings.Contains(sk.Body, "project body") {
		t.Fatalf("body = %q", sk.Body)
	}
}

func TestBolingCodeGuideDisabled(t *testing.T) {
	store := skill.New(skill.Options{
		HomeDir:       t.TempDir(),
		DisabledNames: []string{"bolingcode-guide"},
	})
	if _, ok := store.Read("bolingcode-guide"); ok {
		t.Fatal("disabled builtin should not be readable")
	}
	for _, s := range store.List() {
		if s.Name == "bolingcode-guide" {
			t.Fatal("disabled builtin should not be listed")
		}
	}
}

func TestBolingCodeGuideIndexStableAcrossCalls(t *testing.T) {
	store := skill.New(skill.Options{HomeDir: t.TempDir()})
	a := skill.IndexBlock(store.List())
	b := skill.IndexBlock(store.List())
	if a != b {
		t.Fatal("skills index not byte-stable across List calls")
	}
}
