// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class NihonKojinBangoReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1234 5678 9018";
        if (NihonKojinBango.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(NihonKojinBango.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(NihonKojinBangoError error) => error switch
        {
                NihonKojinBangoError.Characters => "This number contains characters that are not allowed.",
                NihonKojinBangoError.Length => "This number has the wrong number of characters.",
                NihonKojinBangoError.Checksum => "This number looks mistyped: its check digit does not match.",
                NihonKojinBangoError.Date => "The date of birth in this number is not a real date.",
                NihonKojinBangoError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = NihonKojinBango.Validate("\u00a7234 5678 9018");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(NihonKojinBango id) => $"stored {id.Value.Length} characters";

        var id = NihonKojinBango.Parse("1234 5678 9018");
        Assert.Equal("123456789018", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("123456789018", NihonKojinBango.Compact("1234 5678 9018"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1234 5678 9018", "\u00a7234 5678 9018", ""];
        var accepted = inputs.Where(NihonKojinBango.IsValid).ToArray();
        Assert.Equal(new[] { "1234 5678 9018" }, accepted);

        var problems = inputs.Select(NihonKojinBango.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<NihonKojinBangoException>(() => NihonKojinBango.Parse("\u00a7234 5678 9018"));
        Assert.Equal(NihonKojinBangoError.Characters, thrown.Error);
        Assert.False(NihonKojinBango.TryParse("\u00a7234 5678 9018", out _));
    }
}
