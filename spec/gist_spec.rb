describe Gist do

  describe "list_all_gists" do
    def list_gist(description)
      gist = {
        'html_url' => 'https://gist.github.com/abc',
        'public' => false,
        'description' => description,
        'files' => { 'one.txt' => {}, 'two.txt' => {} }
      }
      Gist.stub(:auth_token).and_return(nil)
      stub_request(:get, 'https://api.github.com/gists?per_page=100').
        to_return(:body => [gist].to_json)
      Gist.list_all_gists
    end

    [nil, "", " \t\n"].each do |description|
      it "lists filenames when the description is #{description.inspect}" do
        expect { list_gist(description) }.
          to output("https://gist.github.com/abc one.txt two.txt (secret)\n").to_stdout
      end
    end

    it "shows a nonblank description on one line instead of filenames" do
      expect { list_gist("first\nsecond") }.
        to output("https://gist.github.com/abc first second (secret)\n").to_stdout
    end
  end

  describe "should_be_public?" do
    it "should return false if -p is specified" do
      Gist.should_be_public?(:private => true).should be_falsy
    end

    it "should return false if legacy_private_gister?" do
      Gist.should_receive(:legacy_private_gister?).and_return(true)
      Gist.should_be_public?.should be_falsy
    end

    it "should return true if --no-private is specified" do
      Gist.stub(:legacy_private_gister?).and_return(true)
      Gist.should_be_public?(:private => false).should be_truthy
    end

    it "should return true by default" do
      Gist.should_be_public?.should be_truthy
    end
  end

end
