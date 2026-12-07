// First-class scopes (Jai beta 0.3.001).

#import "Basic";

Alpha :: (c1 := #scope_caller) #expand {
    value := 19;
    Beta(c1);
}

Beta :: (c1: Scope, c2 := #scope_caller) #expand {
    result := c1.value + c2.value;
    print("Result is %\n", result);
}

Iterate_Macro :: (num_iterations: int, body: Code) #expand {
    iterator :: #scope_make(#scope_parent(body));
    user :: #scope_make(iterator);

    for index: 0..num_iterations-1 {
        value := index*index + 1;
        #scope_bind(iterator)(index, value);
        #insert,scope(user) body;
    }
}

List :: struct { items: [..] int; }

for_expansion :: (list: *List, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    for i: 0..list.items.count-1 {
        it := list.items[i];
        it_index := i;
        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) body;
    }
}

Deferred :: (cs := #scope_caller) #expand {
    defer,scope(cs) print("Done with caller's scope.\n");
    push_context,defer_pop(cs) context;
}

Bail :: () #expand {
    return,invoker;
}

directives :: () {
    x := 3;
    a :: #scope_current;
    b :: #scope_ident(x);
    c :: #scope_arguments(directives);
    d :: #scope_returns(directives);
    e :: #scope_constants(List);
    f :: #scope_body(directives);
    g :: #scope_parent();
    h :: #scope_parent(a);
    if x > 5 {
        defer,scope(#scope_ident(x)) print("Done!\n");
    }
}

// Jai beta 0.3.002: return a Scope as a constant; the caller `using`s it.
Make_Counter :: () -> Scope #expand {
    scope :: #scope_make(null);
    total := 10;
    #scope_bind(scope)(total);
    return,macro_constant scope;
}

uses_macro_scope :: () {
    using Make_Counter();
    print("%\n", total);
}

old_name :: (data: string) #compiler "internal_name" #deprecated "Use new_name.";

main :: () {
    value := 23;
    Alpha();
    Iterate_Macro(8, #code { print("[%] value %\n", index, value); });
}
